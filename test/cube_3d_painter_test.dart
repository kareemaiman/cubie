import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/widgets/cube_3d_painter.dart';

void main() {
  group("3D Projection Vector & Painter Tests", () {
    test("Vector3D rotation Y and X math", () {
      const v = Vector3D(1.0, 0.0, 0.0);
      final rotatedY = v.rotateY(3.14159 / 2); // 90 deg rotation Y
      expect(rotatedY.x, closeTo(0.0, 0.001));
      expect(rotatedY.z, closeTo(-1.0, 0.001));
    });

    test("Cube3DPainter instantiates with facelets map", () {
      final faces = {
        for (var c in CubeColor.values) c: List.filled(9, c)
      };

      final painter = Cube3DPainter(
        scannedFaces: faces,
        yaw: 0.5,
        pitch: 0.5,
      );

      expect(painter.scannedFaces.length, equals(6));
      expect(painter.yaw, equals(0.5));
      expect(painter.pitch, equals(0.5));
    });
  });
}
