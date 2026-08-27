import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';
import 'package:rubiks_cube_solver/domain/models/dynamic_face_orientor.dart';
import 'package:rubiks_cube_solver/domain/models/cube_digital_twin.dart';
import 'package:rubiks_cube_solver/domain/models/facelet.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';

void main() {
  group("Scanner Provider Tests", () {
    test("Initial state starts at face step 0 (White)", () {
      final provider = ScannerProvider();
      expect(provider.currentStepIndex, equals(0));
      expect(provider.currentTargetFace, equals(CubeColor.white));
      expect(provider.scannedFaces.isEmpty, isTrue);
    });

    test("Saving 6 faces triggers validation and solver execution for scrambled cube", () async {
      final provider = ScannerProvider();

      // Scramble: apply R U R' U' to solved state
      final s = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB'.split('');
      KociembaSolver.applyMoveToState(s, "R");
      KociembaSolver.applyMoveToState(s, "U");
      KociembaSolver.applyMoveToState(s, "R'");
      KociembaSolver.applyMoveToState(s, "U'");

      final faceOrders = [CubeColor.white, CubeColor.red, CubeColor.green, CubeColor.yellow, CubeColor.orange, CubeColor.blue];
      int idx = 0;
      for (final color in faceOrders) {
        final faceColors = <CubeColor>[];
        for (int i = 0; i < 9; i++) {
          faceColors.add(CubeColorUtils.fromNotation(s[idx++]));
        }
        await provider.saveFace(faceColors);
      }

      expect(provider.scannedFaces.length, equals(6));
      expect(provider.validationResult, isNotNull);
      expect(provider.validationResult!.isValid, isTrue);
      expect(provider.solutionResult, isNotNull);
      expect(provider.solutionResult!.isSolved, isTrue);
      expect(provider.solutionResult!.moveCount, greaterThan(0));
    });

    test("Resetting scan clears progress back to step 0", () {
      final provider = ScannerProvider();
      provider.saveFace(List.filled(9, CubeColor.white));
      expect(provider.currentStepIndex, equals(1));

      provider.resetScan();
      expect(provider.currentStepIndex, equals(0));
      expect(provider.scannedFaces.isEmpty, isTrue);
    });

    test("Setting 6-center scheme derives adjacents automatically for all faces", () {
      final provider = ScannerProvider();
      
      // Configure 6 centers upfront
      final success = provider.setCenterScheme(
        up: CubeColor.white,
        down: CubeColor.yellow,
        front: CubeColor.green,
        back: CubeColor.blue,
        right: CubeColor.red,
        left: CubeColor.orange,
      );
      expect(success, isTrue);

      // Verify derived adjacents:
      // White (UP): [Back(Blue), Right(Red), Front(Green), Left(Orange)]
      final whiteAdj = provider.getAdjacentCenters(CubeColor.white);
      expect(whiteAdj[0], equals(CubeColor.blue));
      expect(whiteAdj[1], equals(CubeColor.red));
      expect(whiteAdj[2], equals(CubeColor.green));
      expect(whiteAdj[3], equals(CubeColor.orange));

      // Green (FRONT): [Up(White), Right(Red), Down(Yellow), Left(Orange)]
      final greenAdj = provider.getAdjacentCenters(CubeColor.green);
      expect(greenAdj[0], equals(CubeColor.white));
      expect(greenAdj[1], equals(CubeColor.red));
      expect(greenAdj[2], equals(CubeColor.yellow));
      expect(greenAdj[3], equals(CubeColor.orange));
    });

    test("Custom 6-center configuration (swapped L/R) derives adjacents and validates successfully", () async {
      final provider = ScannerProvider();

      // Set custom centers: Right is Orange, Left is Red
      final success = provider.setCenterScheme(
        up: CubeColor.white,
        down: CubeColor.yellow,
        front: CubeColor.green,
        back: CubeColor.blue,
        right: CubeColor.orange,
        left: CubeColor.red,
      );
      expect(success, isTrue);

      expect(provider.rightCenter, equals(CubeColor.orange));
      expect(provider.leftCenter, equals(CubeColor.red));

      // Verify propagation to Green face adjacents (F)
      // Up=White, Right=Orange, Down=Yellow, Left=Red
      final greenAdjacents = provider.getAdjacentCenters(CubeColor.green);
      expect(greenAdjacents[1], equals(CubeColor.orange)); // RIGHT is Orange
      expect(greenAdjacents[3], equals(CubeColor.red));    // LEFT is Red

      // Construct a solved custom layout cube:
      // White on U, Yellow on D, Green on F, Blue on B, Orange on R (Right), Red on L (Left)
      final customFaces = {
        CubeColor.white: List.filled(9, CubeColor.white),
        CubeColor.yellow: List.filled(9, CubeColor.yellow),
        CubeColor.green: List.filled(9, CubeColor.green),
        CubeColor.blue: List.filled(9, CubeColor.blue),
        CubeColor.orange: List.filled(9, CubeColor.orange), // On the physical Right
        CubeColor.red: List.filled(9, CubeColor.red),       // On the physical Left
      };

      // Populate scannedFaces in provider
      for (final entry in customFaces.entries) {
        provider.updateFaceStickers(entry.key, entry.value);
      }

      // Trigger solve and verify validation passes
      await provider.triggerSolve();
      expect(provider.validationResult, isNotNull);
      expect(provider.validationResult!.isValid, isTrue);
      expect(provider.solutionResult, isNotNull);
      expect(provider.solutionResult!.isSolved, isTrue);
    });

    test("User physical custom cube solves successfully with setCenterScheme", timeout: const Timeout(Duration(minutes: 1)), () async {
      final provider = ScannerProvider();

      // Configure centers upfront for custom layout:
      // Up: White, Down: Yellow, Front: Orange, Back: Red, Right: Green, Left: Blue
      provider.setCenterScheme(
        up: CubeColor.white,
        down: CubeColor.yellow,
        front: CubeColor.orange,
        back: CubeColor.red,
        right: CubeColor.green,
        left: CubeColor.blue,
      );

      // Verify layout propagation
      expect(provider.upCenter, equals(CubeColor.white));
      expect(provider.rightCenter, equals(CubeColor.green));
      expect(provider.leftCenter, equals(CubeColor.blue));

      // Define stickers for each of the 6 faces as provided (with Top-Front-Left corner orientation aligned):
      final whiteStickers = [
        CubeColor.yellow, CubeColor.yellow, CubeColor.white,
        CubeColor.red, CubeColor.white, CubeColor.red,
        CubeColor.green, CubeColor.orange, CubeColor.white
      ];

      final yellowStickers = [
        CubeColor.red, CubeColor.white, CubeColor.green,
        CubeColor.white, CubeColor.yellow, CubeColor.blue,
        CubeColor.yellow, CubeColor.blue, CubeColor.blue
      ];

      final redStickers = [
        CubeColor.green, CubeColor.blue, CubeColor.orange,
        CubeColor.orange, CubeColor.red, CubeColor.blue,
        CubeColor.yellow, CubeColor.orange, CubeColor.white
      ];

      final greenStickers = [
        CubeColor.orange, CubeColor.green, CubeColor.orange,
        CubeColor.white, CubeColor.green, CubeColor.yellow,
        CubeColor.red, CubeColor.green, CubeColor.blue
      ];

      final orangeStickers = [
        CubeColor.yellow, CubeColor.green, CubeColor.blue,
        CubeColor.yellow, CubeColor.orange, CubeColor.red,
        CubeColor.white, CubeColor.orange, CubeColor.green
      ];

      final blueStickers = [
        CubeColor.blue, CubeColor.yellow, CubeColor.orange,
        CubeColor.white, CubeColor.blue, CubeColor.green,
        CubeColor.red, CubeColor.red, CubeColor.red
      ];

      // Align the stickers matching the user's scan orientation before updating the provider:
      final whiteAligned = DynamicFaceOrientor.orientFaceletMatrix(
        matrix: whiteStickers,
        faceCenter: CubeColor.white,
        observedUpCenter: CubeColor.red,
        expectedUpCenter: provider.getAdjacentCenters(CubeColor.white)[0],
        customNeighbors: provider.getAdjacentCenters(CubeColor.white),
      );

      final yellowAligned = DynamicFaceOrientor.orientFaceletMatrix(
        matrix: yellowStickers,
        faceCenter: CubeColor.yellow,
        observedUpCenter: CubeColor.red,
        expectedUpCenter: provider.getAdjacentCenters(CubeColor.yellow)[0],
        customNeighbors: provider.getAdjacentCenters(CubeColor.yellow),
      );

      final redAligned = DynamicFaceOrientor.orientFaceletMatrix(
        matrix: redStickers,
        faceCenter: CubeColor.red,
        observedUpCenter: CubeColor.white,
        expectedUpCenter: provider.getAdjacentCenters(CubeColor.red)[0],
        customNeighbors: provider.getAdjacentCenters(CubeColor.red),
      );

      final greenAligned = DynamicFaceOrientor.orientFaceletMatrix(
        matrix: greenStickers,
        faceCenter: CubeColor.green,
        observedUpCenter: CubeColor.white,
        expectedUpCenter: provider.getAdjacentCenters(CubeColor.green)[0],
        customNeighbors: provider.getAdjacentCenters(CubeColor.green),
      );

      final orangeAligned = DynamicFaceOrientor.orientFaceletMatrix(
        matrix: orangeStickers,
        faceCenter: CubeColor.orange,
        observedUpCenter: CubeColor.white,
        expectedUpCenter: provider.getAdjacentCenters(CubeColor.orange)[0],
        customNeighbors: provider.getAdjacentCenters(CubeColor.orange),
      );

      final blueAligned = DynamicFaceOrientor.orientFaceletMatrix(
        matrix: blueStickers,
        faceCenter: CubeColor.blue,
        observedUpCenter: CubeColor.white,
        expectedUpCenter: provider.getAdjacentCenters(CubeColor.blue)[0],
        customNeighbors: provider.getAdjacentCenters(CubeColor.blue),
      );

      provider.updateFaceStickers(CubeColor.white, whiteAligned);
      provider.updateFaceStickers(CubeColor.yellow, yellowAligned);
      provider.updateFaceStickers(CubeColor.red, redAligned);
      provider.updateFaceStickers(CubeColor.green, greenAligned);
      provider.updateFaceStickers(CubeColor.orange, orangeAligned);
      provider.updateFaceStickers(CubeColor.blue, blueAligned);

      // Print all standardized cubie stickers for debugging
      final stdFaces = provider.getStandardBoyScannedFaces();
      final allFacelets = <Facelet>[];
      int globalIdx = 0;
      final stdScanSequence = [
        CubeColor.white,
        CubeColor.red,
        CubeColor.green,
        CubeColor.yellow,
        CubeColor.orange,
        CubeColor.blue,
      ];
      for (final color in stdScanSequence) {
        final faceColors = stdFaces[color]!;
        for (final fc in faceColors) {
          allFacelets.add(Facelet(index: globalIdx++, color: fc));
        }
      }
      final cubeState = CubeState.fromSingmasterString(
        allFacelets.map((f) => f.notation).join()
      );
      final twin = cubeState.toDigitalTwin();
      for (final c in twin.cubies) {
        final colors = c.stickers.values.map((col) => col.name.toUpperCase()).toList();
        print("Standardized Cubie at pos ${c.position.x}, ${c.position.y}, ${c.position.z} (${c.type}): $colors");
      }

      // Trigger solve and verify results
      await provider.triggerSolve();

      expect(provider.validationResult, isNotNull);
      if (!provider.validationResult!.isValid) {
        fail("Validation failed: ${provider.validationResult!.errorMessage}");
      }
      expect(provider.validationResult!.isValid, isTrue);
      expect(provider.solutionResult, isNotNull);
      expect(provider.solutionResult!.isSolved, isTrue);
    });
  });
}
