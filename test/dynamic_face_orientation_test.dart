import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color_scheme.dart';
import 'package:rubiks_cube_solver/domain/models/dynamic_face_orientor.dart';

void main() {
  group("Dynamic Center Orientation & Custom Color Scheme Tests", () {
    test("Standard BOY color scheme detects opposite center pairs", () {
      final scheme = CubeColorScheme.standardBOY();

      expect(scheme.isOppositePair(CubeColor.white, CubeColor.yellow), isTrue);
      expect(scheme.isOppositePair(CubeColor.red, CubeColor.orange), isTrue);
      expect(scheme.isOppositePair(CubeColor.green, CubeColor.blue), isTrue);

      expect(scheme.isOppositePair(CubeColor.white, CubeColor.green), isFalse);
      expect(scheme.isOppositePair(CubeColor.red, CubeColor.blue), isFalse);
    });

    test("DynamicFaceOrientor rotates 3x3 matrix 90 degrees clockwise", () {
      final matrix = [
        CubeColor.white, CubeColor.red, CubeColor.green,
        CubeColor.yellow, CubeColor.orange, CubeColor.blue,
        CubeColor.white, CubeColor.red, CubeColor.green,
      ];

      final rotated = DynamicFaceOrientor.rotateClockwise(matrix);

      expect(rotated[0], equals(CubeColor.white));
      expect(rotated[2], equals(CubeColor.white));
      expect(rotated[8], equals(CubeColor.green));
    });

    test("DynamicFaceOrientor rotates 3x3 matrix 180 degrees", () {
      final matrix = [
        CubeColor.white, CubeColor.red, CubeColor.green,
        CubeColor.yellow, CubeColor.orange, CubeColor.blue,
        CubeColor.white, CubeColor.red, CubeColor.green,
      ];

      final rotated = DynamicFaceOrientor.rotate180(matrix);

      expect(rotated[0], equals(CubeColor.green));
      expect(rotated[8], equals(CubeColor.white));
    });

    test("DynamicFaceOrientor automatically aligns facelet matrix to expectedUpCenter", () {
      final matrix = [
        CubeColor.white, CubeColor.white, CubeColor.white,
        CubeColor.red, CubeColor.green, CubeColor.red,
        CubeColor.yellow, CubeColor.yellow, CubeColor.yellow,
      ];

      // Scanned with Blue pointing UP on Green face (180 degrees rotated from White)
      final aligned = DynamicFaceOrientor.orientFaceletMatrix(
        matrix: matrix,
        faceCenter: CubeColor.green,
        observedUpCenter: CubeColor.yellow,
        expectedUpCenter: CubeColor.white,
      );

      expect(aligned[0], equals(CubeColor.yellow));
      expect(aligned[8], equals(CubeColor.white));
    });
  });
}
