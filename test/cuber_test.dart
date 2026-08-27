import 'package:flutter_test/flutter_test.dart';
import 'package:cuber/cuber.dart' as c;
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';

void main() {
  test("Check move simulation against cuber", () {
    const sStr = "DDUBUBRFUFRFURDBRLDRLDFBUFRLLDLDURUBLDFULRBBBRLFFBLDFU";
    final cube = c.Cube.from(sStr);
    final solution = cube.solve()!;
    final moves = solution.algorithm.moves.map((m) => m.toString()).toList();
    print("Moves from cuber: $moves");

    // Apply moves using cuber's internal engine
    var cuberEndCube = cube;
    for (final m in solution.algorithm.moves) {
      cuberEndCube = cuberEndCube.move(m);
    }
    print("Cuber end cube is solved: ${cuberEndCube.isSolved}");

    // Apply moves using our applyMoveToState
    final testState = List<String>.from(sStr.split(''));
    for (final move in moves) {
      KociembaSolver.applyMoveToState(testState, move);
    }
    print("c.Cube.solved.definition: ${c.Cube.solved.definition}");
  });
}
