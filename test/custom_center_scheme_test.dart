import 'package:cuber/cuber.dart' as c;
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';

/// Cuber face order: U, R, F, D, L, B
const _faceOrder = [
  CubeColor.white,
  CubeColor.red,
  CubeColor.green,
  CubeColor.yellow,
  CubeColor.orange,
  CubeColor.blue,
];

/// Every way of holding a standard cube, as (up, front) colors with the
/// matching right color.
const _orientations = <(CubeColor, CubeColor, CubeColor)>[
  (CubeColor.white, CubeColor.green, CubeColor.red),
  (CubeColor.yellow, CubeColor.blue, CubeColor.red),
  (CubeColor.green, CubeColor.yellow, CubeColor.red),
  (CubeColor.red, CubeColor.green, CubeColor.yellow),
  (CubeColor.blue, CubeColor.white, CubeColor.red),
  (CubeColor.orange, CubeColor.green, CubeColor.white),
];

CubeColor _opposite(CubeColor color) => switch (color) {
      CubeColor.white => CubeColor.yellow,
      CubeColor.yellow => CubeColor.white,
      CubeColor.green => CubeColor.blue,
      CubeColor.blue => CubeColor.green,
      CubeColor.red => CubeColor.orange,
      CubeColor.orange => CubeColor.red,
    };

void main() {
  final scramble = c.Cube.solved
      .move(c.Move.right)
      .move(c.Move.up)
      .move(c.Move.front)
      .definition;

  for (final (up, front, right) in _orientations) {
    test('scan with ${up.name} on top and ${front.name} in front', () async {
      final provider = ScannerProvider();
      expect(
        provider.setCenterScheme(
          up: up,
          down: _opposite(up),
          front: front,
          back: _opposite(front),
          right: right,
          left: _opposite(right),
        ),
        isTrue,
      );

      // Paint the scramble with this cube's colors, keyed by physical center.
      final physical = <CubeColor, List<CubeColor>>{};
      for (int face = 0; face < 6; face++) {
        physical[provider.fromStandardBoy[_faceOrder[face]]!] = [
          for (int i = 0; i < 9; i++)
            provider.fromStandardBoy[
                CubeColorUtils.fromNotation(scramble[face * 9 + i])]!,
        ];
      }
      for (final color in scanSequence) {
        await provider.saveFace(physical[color]!);
      }

      final std = provider.getStandardBoyScannedFaces();
      final rebuilt = CubeState.fromSingmasterString(
        [for (final face in _faceOrder) ...std[face]!]
            .map((color) => color.notation)
            .join(),
      );
      expect(rebuilt.toSingmasterString(), scramble);
      expect(provider.validationResult?.errorMessage, isNull);
      expect(provider.solutionResult?.isSolved, isTrue);
    });
  }
}
