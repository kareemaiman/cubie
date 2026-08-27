import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_digital_twin.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';
import 'package:rubiks_cube_solver/domain/models/cubie.dart';

void main() {
  group("26-Cubie Digital Twin Architecture Tests", () {
    test("Solved CubeState constructs exactly 26 physical cubies", () {
      final state = CubeState.solved();
      final twin = state.toDigitalTwin();

      expect(twin.cubies.length, equals(26));
      expect(twin.centers.length, equals(6));
      expect(twin.edges.length, equals(12));
      expect(twin.corners.length, equals(8));
    });

    test("Center cubies have exactly 1 sticker", () {
      final state = CubeState.solved();
      final twin = state.toDigitalTwin();

      for (final centerCubie in twin.centers) {
        expect(centerCubie.stickers.length, equals(1));
      }
    });

    test("Edge cubies have exactly 2 stickers", () {
      final state = CubeState.solved();
      final twin = state.toDigitalTwin();

      for (final edgeCubie in twin.edges) {
        expect(edgeCubie.stickers.length, equals(2));
      }
    });

    test("Corner cubies have exactly 3 stickers", () {
      final state = CubeState.solved();
      final twin = state.toDigitalTwin();

      for (final cornerCubie in twin.corners) {
        expect(cornerCubie.stickers.length, equals(3));
      }
    });

    test("Solved Digital Twin passes physical integrity validation", () {
      final state = CubeState.solved();
      final twin = state.toDigitalTwin();

      expect(twin.validatePhysicalIntegrity(), isTrue);

      // Verify each of the 8 corners has valid 3-color combination
      for (final corner in twin.corners) {
        final colors = corner.stickers.values.toSet();
        expect(colors.length, equals(3));
        expect(colors.contains(CubeColor.white) && colors.contains(CubeColor.yellow), isFalse);
        expect(colors.contains(CubeColor.red) && colors.contains(CubeColor.orange), isFalse);
        expect(colors.contains(CubeColor.green) && colors.contains(CubeColor.blue), isFalse);
      }
    });

    test("Scanned matrix with opposite colors on same corner fails physical integrity", () {
      final solvedStateMap = CubeState.solved().toScannedFacesMap();
      
      // Inject Red on White facelet corner (index 0) where Orange already exists on adjacent face (UBL corner)
      final corruptMap = Map<CubeColor, List<CubeColor>>.from(solvedStateMap);
      corruptMap[CubeColor.white] = List.from(corruptMap[CubeColor.white]!)..[0] = CubeColor.red; // UBL has Red on U and Orange on L (opposite pair!)

      final twin = CubeDigitalTwin.fromScannedFaces(corruptMap);
      expect(twin.validatePhysicalIntegrity(), isFalse);
    });
  });
}
