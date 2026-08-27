import 'package:flutter_test/flutter_test.dart';
import 'package:cuber/cuber.dart' as c;
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';
import 'package:rubiks_cube_solver/domain/models/cube_digital_twin.dart';
import 'package:rubiks_cube_solver/domain/models/dynamic_face_orientor.dart';
import 'package:rubiks_cube_solver/domain/models/facelet.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';
import 'package:rubiks_cube_solver/domain/validation/cube_validator.dart';

void main() {
  test("Solve user custom physical cube and verify virtually on Digital Twin", () async {
    final provider = ScannerProvider();

    // 1. Configure user custom center layout
    provider.updateDirectionColor(CubeColor.white, 'TOP', CubeColor.red);
    provider.updateDirectionColor(CubeColor.white, 'RIGHT', CubeColor.green);
    provider.updateDirectionColor(CubeColor.white, 'BOTTOM', CubeColor.orange);
    provider.updateDirectionColor(CubeColor.white, 'LEFT', CubeColor.blue);

    // 2. Define the exact 6 sticker grids entered by the user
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

    // 3. Align each face according to scan orientation conventions:
    // White & Yellow scanned with Red UP
    // Red, Green, Orange, Blue scanned with White UP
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

    // 4. Translate to standard Singmaster string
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

    final singmasterStr = allFacelets.map((f) => f.notation).join();
    print("\n--- TRANSLATED SINGMASTER STRING ---");
    print(singmasterStr);

    final cubeState = CubeState.fromSingmasterString(singmasterStr);
    final validation = CubeValidator.validate(cubeState);
    print("\n--- VALIDATION RESULT ---");
    print("Is Valid: ${validation.isValid}");
    if (!validation.isValid) {
      print("Validation Error: ${validation.errorMessage}");
      return;
    }

    // 5. Construct Initial Digital Twin
    final twin = cubeState.toDigitalTwin();
    print("\n--- INITIAL DIGITAL TWIN ---");
    print("Initial Cubies Count: ${twin.cubies.length}");
    print("Is Initially Solved: ${cubeState.isSolved}");

    // 6. Run Solver Engine
    final solver = KociembaSolver();
    final solution = await solver.solve(cubeState);

    print("\n--- SOLVER SOLUTION RESULT ---");
    print("Is Solved: ${solution.isSolved}");
    print("Move Count: ${solution.moveCount}");
    print("Move Sequence: ${solution.moves.join(' ')}");

    // 7. Virtually apply the moves to verify on Digital Twin
    var simCube = c.Cube.from(singmasterStr);
    for (int i = 0; i < solution.moves.length; i++) {
      final move = solution.moves[i];
      final moveEnum = c.Move.values.firstWhere((m) => m.toString() == move);
      simCube = simCube.move(moveEnum);
      print("Step ${i + 1}/${solution.moves.length}: Applied $move");
    }

    print("\n--- FINAL DIGITAL TWIN VERIFICATION ---");
    print("Final State Singmaster: ${simCube.definition}");
    print("Final State Is Solved: ${simCube.isSolved}");
    expect(simCube.isSolved, isTrue);

    // Reconstruct solved faces from cuber definition
    final solvedFaces = <CubeColor, List<CubeColor>>{};
    final def = simCube.definition;
    int sIdx = 0;
    for (final color in stdScanSequence) {
      final colors = <CubeColor>[];
      for (int i = 0; i < 9; i++) {
        final char = def[sIdx++];
        colors.add(CubeColorUtils.fromNotation(char));
      }
      solvedFaces[color] = colors;
    }

    final solvedTwin = CubeDigitalTwin.fromScannedFaces(solvedFaces, colorMap: provider.fromStandardBoy);
    expect(solvedTwin.cubies.length, equals(26));
    for (final cubie in solvedTwin.cubies) {
      final colors = cubie.stickers.values.toList();
      // Ensure no cubie has duplicate colors on different sides
      expect(colors.toSet().length, equals(colors.length));
    }
  });
}
