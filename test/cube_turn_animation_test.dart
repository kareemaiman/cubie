import 'dart:math';

import 'package:cuber/cuber.dart' as c;
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_digital_twin.dart';
import 'package:rubiks_cube_solver/presentation/widgets/cube_3d_painter.dart';

const _order = [
  CubeColor.white,
  CubeColor.red,
  CubeColor.green,
  CubeColor.yellow,
  CubeColor.orange,
  CubeColor.blue,
];

/// Every sticker as "position normal color", posed as [turning] starts
Set<String> _stickers(c.Cube cube, {String? turning}) {
  final faces = {
    for (var f = 0; f < 6; f++)
      _order[f]: [
        for (var i = 0; i < 9; i++) CubeColorUtils.fromNotation(cube.definition[f * 9 + i]),
      ],
  };
  return {
    for (final cubie in CubeDigitalTwin.fromScannedFaces(faces).cubies)
      for (final sticker in cubie.stickers.entries)
        () {
          var position = Vector3D(
            cubie.position.x.toDouble(),
            cubie.position.y.toDouble(),
            cubie.position.z.toDouble(),
          );
          var normal = Vector3D(
            sticker.key.x.toDouble(),
            sticker.key.y.toDouble(),
            sticker.key.z.toDouble(),
          );
          if (turning != null) {
            final angle = Cube3DPainter.startAngle(cubie.position, turning);
            if (angle != 0) {
              position = Cube3DPainter.turn(position, turning, angle);
              normal = Cube3DPainter.turn(normal, turning, angle);
            }
          }
          String text(Vector3D v) => '${v.x.round()},${v.y.round()},${v.z.round()}';
          return '${text(position)} ${text(normal)} ${sticker.value.name}';
        }(),
  };
}

void main() {
  test('every turn animation starts from the colors shown before the move', () {
    final random = Random(7);
    var before = c.Cube.solved;
    for (var i = 0; i < 30; i++) {
      before = before.move(c.Move.values[random.nextInt(c.Move.values.length)]);
    }

    for (final face in ['U', 'D', 'F', 'B', 'R', 'L']) {
      for (final name in [face, "$face'", '${face}2']) {
        final move = c.Move.values.firstWhere((m) => m.toString() == name);
        expect(_stickers(before.move(move), turning: name), _stickers(before), reason: name);
      }
    }
  });

  test('the default view shows the top, front and right faces', () {
    bool visible(double x, double y, double z) =>
        Cube3DPainter.toCamera(Vector3D(x, y, z), 0.6, 0.4).z < 0;
    expect(visible(0, -1, 0), isTrue, reason: 'top');
    expect(visible(0, 0, 1), isTrue, reason: 'front');
    expect(visible(1, 0, 0), isTrue, reason: 'right');

    // Not mirrored: the right face is drawn to the right of the front face
    final right = Cube3DPainter.toCamera(const Vector3D(1, 0, 0), 0.6, 0.4);
    final front = Cube3DPainter.toCamera(const Vector3D(0, 0, 1), 0.6, 0.4);
    expect(right.x, greaterThan(front.x));
  });
}
