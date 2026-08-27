import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';
import 'package:rubiks_cube_solver/domain/validation/cube_validator.dart';
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';

void main() {
  group("Cube State & Notation Tests", () {
    test("Solved CubeState has 54 facelets and 9 of each color", () {
      final state = CubeState.solved();
      expect(state.facelets.length, equals(54));
      
      final counts = state.getColorCounts();
      for (final color in CubeColor.values) {
        expect(counts[color], equals(9));
      }
    });

    test("CubeState.fromSingmasterString parses valid notation", () {
      final solvedStr = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';
      final state = CubeState.fromSingmasterString(solvedStr);
      expect(state.toSingmasterString(), equals(solvedStr));
      expect(state.isSolved, isTrue);
    });

    test("CubeState.isSolved returns false for scrambled cube", () {
      final stateChars = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB'.split('');
      KociembaSolver.applyMoveToState(stateChars, "R");
      final scrambledState = CubeState.fromSingmasterString(stateChars.join(''));
      expect(scrambledState.isSolved, isFalse);
    });
  });

  group("Cube State Validation Tests", () {
    test("Solved cube passes validation", () {
      final state = CubeState.solved();
      final result = CubeValidator.validate(state);
      expect(result.isValid, isTrue);
      expect(result.errorMessage, isNull);
    });

    test("Cube state with invalid sticker counts fails validation", () {
      // Modify one White sticker to Yellow (10 Yellows, 8 Whites)
      final invalidStr = 'UUUUUUUUYRRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';
      final state = CubeState.fromSingmasterString(invalidStr);
      final result = CubeValidator.validate(state);
      expect(result.isValid, isFalse);
      expect(result.errorMessage, contains("Incorrect count for color white"));
    });
  });

  group("Kociemba Solver Tests", () {
    test("Solving solved cube returns 0 moves", () async {
      final solver = KociembaSolver();
      final state = CubeState.solved();
      final result = await solver.solve(state);
      expect(result.isSolved, isTrue);
      expect(result.moveCount, equals(0));
    });

    test("Solving invalid cube state returns failure", () async {
      final solver = KociembaSolver();
      final invalidStr = 'UUUUUUUUYRRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';
      final state = CubeState.fromSingmasterString(invalidStr);
      final result = await solver.solve(state);
      expect(result.isSolved, isFalse);
      expect(result.error, isNotNull);
    });

    test("Solving scrambled cube returns moves that solve the cube", () async {
      final solver = KociembaSolver();
      final stateChars = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB'.split('');

      // Scramble with "R U R' U'"
      KociembaSolver.applyMoveToState(stateChars, "R");
      KociembaSolver.applyMoveToState(stateChars, "U");
      KociembaSolver.applyMoveToState(stateChars, "R'");
      KociembaSolver.applyMoveToState(stateChars, "U'");

      final scrambledState = CubeState.fromSingmasterString(stateChars.join(''));
      final result = await solver.solve(scrambledState);
      expect(result.isSolved, isTrue);

      // Apply solution moves to scrambled state
      final testState = List<String>.from(stateChars);
      for (final move in result.moves) {
        KociembaSolver.applyMoveToState(testState, move);
      }
      expect(testState.join(''), equals('UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB'));
      expect(result.moveCount, lessThanOrEqualTo(KociembaSolver.maxSolutionMoves));
    });

    test("KociembaSolver maxSolutionMoves upper limit constant is set to 30", () {
      expect(KociembaSolver.maxSolutionMoves, equals(30));
    });
  });
}
