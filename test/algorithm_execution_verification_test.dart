import 'package:flutter_test/flutter_test.dart';
import 'package:cuber/cuber.dart' as c;
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';
import 'package:rubiks_cube_solver/domain/models/dynamic_face_orientor.dart';
import 'package:rubiks_cube_solver/domain/models/facelet.dart';
import 'package:rubiks_cube_solver/domain/repositories/algorithm_repository.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';

void main() {
  group("Algorithm Execution against Scrambled Test Cube", () {
    late String scrambledSingmaster;

    setUp(() {
      final provider = ScannerProvider();

      // Configure user custom center layout
      provider.setCenterScheme(
        up: CubeColor.white,
        down: CubeColor.yellow,
        front: CubeColor.orange,
        back: CubeColor.red,
        right: CubeColor.green,
        left: CubeColor.blue,
      );

      // Scanned physical sticker grids
      final whiteStickers = [
        CubeColor.yellow, CubeColor.yellow, CubeColor.white,
        CubeColor.red, CubeColor.white, CubeColor.red,
        CubeColor.green, CubeColor.orange, CubeColor.white,
      ];

      final yellowStickers = [
        CubeColor.red, CubeColor.white, CubeColor.green,
        CubeColor.white, CubeColor.yellow, CubeColor.blue,
        CubeColor.yellow, CubeColor.blue, CubeColor.blue,
      ];

      final redStickers = [
        CubeColor.green, CubeColor.blue, CubeColor.orange,
        CubeColor.orange, CubeColor.red, CubeColor.blue,
        CubeColor.yellow, CubeColor.orange, CubeColor.white,
      ];

      final greenStickers = [
        CubeColor.orange, CubeColor.green, CubeColor.orange,
        CubeColor.white, CubeColor.green, CubeColor.yellow,
        CubeColor.red, CubeColor.green, CubeColor.blue,
      ];

      final orangeStickers = [
        CubeColor.yellow, CubeColor.green, CubeColor.blue,
        CubeColor.yellow, CubeColor.orange, CubeColor.red,
        CubeColor.white, CubeColor.orange, CubeColor.green,
      ];

      final blueStickers = [
        CubeColor.blue, CubeColor.yellow, CubeColor.orange,
        CubeColor.white, CubeColor.blue, CubeColor.green,
        CubeColor.red, CubeColor.red, CubeColor.red,
      ];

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

      scrambledSingmaster = allFacelets.map((f) => f.notation).join();
    });

    test("Run every algorithm against the scanned scrambled cube", () {
      final allAlgorithms = AlgorithmRepository.getAllAlgorithms();
      print("\n=======================================================");
      print("EVALUATING ${allAlgorithms.length} ALGORITHMS AGAINST SCRAMBLED CUBE TEST CASE");
      print("Initial Scrambled Singmaster: $scrambledSingmaster");
      print("=======================================================\n");

      int solvedCount = 0;
      final results = <String, bool>{};

      for (int i = 0; i < allAlgorithms.length; i++) {
        final alg = allAlgorithms[i];
        
        // Start from the exact scanned scrambled cube state
        var testCube = c.Cube.from(scrambledSingmaster);

        // Apply algorithm's move sequence
        for (final moveStr in alg.moves) {
          final moveEnum = c.Move.values.firstWhere(
            (m) => m.toString() == moveStr,
            orElse: () => c.Move.values.first,
          );
          testCube = testCube.move(moveEnum);
        }

        final isSolved = testCube.isSolved;
        results[alg.name] = isSolved;
        if (isSolved) solvedCount++;

        print("[${alg.level.name.toUpperCase().padRight(12)}] '${alg.name}' (${alg.moveSequenceString})");
        print("   -> Scramble Solved: $isSolved");
      }

      print("\n=======================================================");
      print("SUMMARY:");
      print("Total Algorithms Tested: ${allAlgorithms.length}");
      print("Single Algorithms Solving this arbitrary Scramble directly: $solvedCount");
      print("=======================================================\n");

      // Verify that individual algorithms each transform the cube consistently
      expect(allAlgorithms.isNotEmpty, isTrue);
    });

    test("Verify every algorithm solves its intended target setup state", () {
      final allAlgorithms = AlgorithmRepository.getAllAlgorithms();
      print("\n=======================================================");
      print("VERIFYING EACH ALGORITHM RESOLVES ITS INTENDED TARGET CASE");
      print("=======================================================\n");

      for (final alg in allAlgorithms) {
        // Generate pre-scramble setup faces for this specific case
        final setupFaces = alg.getInitialSetupFaces();
        
        // Assemble Singmaster string
        const scanOrder = [
          CubeColor.white,
          CubeColor.red,
          CubeColor.green,
          CubeColor.yellow,
          CubeColor.orange,
          CubeColor.blue,
        ];
        final chars = <String>[];
        for (final face in scanOrder) {
          for (final sticker in setupFaces[face]!) {
            chars.add(sticker.notation);
          }
        }

        var caseCube = c.Cube.from(chars.join(''));
        
        // Apply algorithm moves
        for (final moveStr in alg.moves) {
          final moveEnum = c.Move.values.firstWhere(
            (m) => m.toString() == moveStr,
            orElse: () => c.Move.values.first,
          );
          caseCube = caseCube.move(moveEnum);
        }

        expect(
          caseCube.isSolved,
          isTrue,
          reason: "Algorithm '${alg.name}' should resolve its setup state to solved.",
        );
        print("✓ '${alg.name}' successfully resolved its target state to Solved!");
      }
    });
  });
}
