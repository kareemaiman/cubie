import 'dart:math';

import 'package:cuber/cuber.dart' as c;
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/solver/beginner_solver.dart';
import 'package:rubiks_cube_solver/solver/facelet_moves.dart';

c.Cube _turn(c.Cube cube, String move) => cube.move(c.Move.values.firstWhere((m) => m.toString() == move));

c.Cube _scramble(Random random) {
  var cube = c.Cube.solved;
  for (var i = 0; i < 40; i++) {
    cube = _turn(cube, FaceletMoves.all[random.nextInt(18)]);
  }
  return cube;
}

void main() {
  test('facelet turns match the cube library', () {
    final cube = _scramble(Random(1));
    for (final move in FaceletMoves.all) {
      expect(FaceletMoves.applyAll(cube.definition, [move]), _turn(cube, move).definition, reason: move);
    }
  });

  test('holding the cube upside down twice changes nothing', () {
    final state = _scramble(Random(2)).definition;
    expect(FaceletMoves.upsideDown(FaceletMoves.upsideDown(state)), state);
    expect(FaceletMoves.upsideDown(c.Cube.solved.definition), c.Cube.solved.definition);
  });

  test('stage by stage turns solve any scramble', () {
    final random = Random(3);
    var longest = 0;
    final watch = Stopwatch()..start();
    for (var round = 0; round < 25; round++) {
      var cube = _scramble(random);
      final stages = BeginnerSolver().solve(cube.definition);
      expect(stages, hasLength(7));
      for (final move in stages.expand((s) => s.moves)) {
        cube = _turn(cube, move);
      }
      expect(cube.definition, c.Cube.solved.definition);
      longest = max(longest, stages.fold(0, (sum, s) => sum + s.moves.length));
    }
    // ignore: avoid_print
    print('25 cubes in ${watch.elapsedMilliseconds} ms, longest solution $longest turns');
  });

  test('a solved cube needs no turns', () {
    final stages = BeginnerSolver().solve(c.Cube.solved.definition);
    expect(stages.expand((s) => s.moves), isEmpty);
  });
}
