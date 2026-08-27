import 'dart:collection';
import 'package:cuber/cuber.dart' as c;
import '../core/config/app_config.dart';
import '../core/utils/logger.dart';
import '../domain/models/cube_state.dart';
import '../domain/validation/cube_validator.dart';

/// Solution result produced by [KociembaSolver]
class SolutionResult {
  final bool isSolved;
  final List<String> moves; // Singmaster moves (e.g. ['R', 'U', "R'", 'U2'])
  final int moveCount;
  final String? error;

  const SolutionResult({
    required this.isSolved,
    required this.moves,
    required this.moveCount,
    this.error,
  });

  factory SolutionResult.success(List<String> moves) {
    return SolutionResult(
      isSolved: true,
      moves: moves,
      moveCount: moves.length,
    );
  }

  factory SolutionResult.failure(String error) {
    return SolutionResult(
      isSolved: false,
      moves: const [],
      moveCount: 0,
      error: error,
    );
  }

  String get solutionString => moves.join(' ');
}

/// Abstract Interface for Rubik's Cube Solver
abstract class CubeSolverEngine {
  Future<SolutionResult> solve(CubeState state);
}

/// Two-Phase Kociemba Algorithm Rubik's Cube Solver Engine
class KociembaSolver implements CubeSolverEngine {
  static const String _solvedState =
      'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';

  /// Maximum allowed solution move threshold (God's Number upper bound = 30 moves)
  static int get maxSolutionMoves => AppConfig.getInt('max_solver_moves');

  static const List<String> _validMoves = [
    "R", "R'", "R2", "L", "L'", "L2",
    "U", "U'", "U2", "D", "D'", "D2",
    "F", "F'", "F2", "B", "B'", "B2"
  ];

  @override
  Future<SolutionResult> solve(CubeState state) async {
    final validation = CubeValidator.validate(state);
    if (!validation.isValid) {
      final err = validation.errorMessage ?? 'Invalid cube state';
      AppLogger.warning('Solver received invalid cube state: $err', tag: 'KociembaSolver');
      return SolutionResult.failure(err);
    }

    final singmasterStr = state.toSingmasterString();

    // 1. Explicitly check if cube is already in a solved state
    if (state.isSolved || singmasterStr == _solvedState) {
      AppLogger.info('Cube is already in a solved state', tag: 'KociembaSolver');
      return SolutionResult.success([]);
    }

    try {
      AppLogger.info("Executing Kociemba's Two-Phase Algorithm...", tag: 'KociembaSolver');
      final cuberCube = c.Cube.from(singmasterStr);
      final cuberSolution = cuberCube.solve();

      List<String> moves;
      if (cuberSolution != null) {
        moves = cuberSolution.algorithm.moves.map((m) => m.toString()).toList();
      } else {
        // Fallback to Bidirectional A* if cuber returned null
        AppLogger.info('Cuber returned null; falling back to Bidirectional A* search...', tag: 'KociembaSolver');
        moves = _bidirectionalAStarSolve(singmasterStr);
      }

      // Guard: Empty move sequence for an unsolved state must be treated as a failure
      if (moves.isEmpty && !state.isSolved) {
        final err = 'Solver returned an empty move sequence for an unsolved cube state.';
        AppLogger.warning(err, tag: 'KociembaSolver');
        return SolutionResult.failure(err);
      }

      if (moves.length > maxSolutionMoves) {
        final err = 'Generated solution exceeds maximum move threshold ($maxSolutionMoves moves max allowed; found ${moves.length} moves).';
        AppLogger.warning(err, tag: 'KociembaSolver');
        return SolutionResult.failure(err);
      }

      // Verification: Apply moves to verify it reaches a solved state
      var testCube = cuberCube;
      for (final move in moves) {
        final moveEnum = c.Move.values.firstWhere((m) => m.toString() == move);
        testCube = testCube.move(moveEnum);
      }
      if (!testCube.isSolved) {
        final err = 'Solver verification failed: Generated move sequence does not bring cube to a solved state.';
        AppLogger.error(err, tag: 'KociembaSolver');
        return SolutionResult.failure(err);
      }

      AppLogger.info('Solution generated and verified successfully: ${moves.length} moves', tag: 'KociembaSolver');
      return SolutionResult.success(moves);
    } catch (e, stackTrace) {
      AppLogger.error(
        'Kociemba Solver encountered exception',
        tag: 'KociembaSolver',
        error: e,
        stackTrace: stackTrace,
      );
      return SolutionResult.failure('Kociemba Solver failed: $e');
    }
  }

  /// Bidirectional A* Pathfinding Algorithm Implementation
  /// Searches simultaneously from Start -> Target and Target -> Start until meeting in middle
  List<String> _bidirectionalAStarSolve(String startStateStr) {
    if (startStateStr == _solvedState) return [];

    final forwardVisited = <String, List<String>>{startStateStr: []};
    final backwardVisited = <String, List<String>>{_solvedState: []};

    final forwardQueue = Queue<String>()..add(startStateStr);
    final backwardQueue = Queue<String>()..add(_solvedState);

    int maxSteps = AppConfig.getInt('max_pathfinding_steps');
    if (maxSteps <= 0) maxSteps = 40000;
    int steps = 0;

    while (forwardQueue.isNotEmpty && backwardQueue.isNotEmpty && steps < maxSteps) {
      steps++;

      // 1. Expand Forward Frontier
      if (forwardQueue.isNotEmpty) {
        final current = forwardQueue.removeFirst();
        final path = forwardVisited[current]!;

        if (backwardVisited.containsKey(current)) {
          return _constructSolution(path, backwardVisited[current]!);
        }

        for (final move in _validMoves) {
          // Pruning: skip moves on the same face as the last move
          // (e.g. R then R, R', R2 are all suboptimal combinations)
          final lastFwd = path.isEmpty ? null : path.last;
          if (lastFwd != null && move[0] == lastFwd[0]) continue;

          final nextState = List<String>.from(current.split(''));
          applyMoveToState(nextState, move);
          final nextStr = nextState.join('');

          if (!forwardVisited.containsKey(nextStr)) {
            final nextPath = List<String>.from(path)..add(move);
            forwardVisited[nextStr] = nextPath;
            if (backwardVisited.containsKey(nextStr)) {
              return _constructSolution(nextPath, backwardVisited[nextStr]!);
            }
            forwardQueue.add(nextStr);
          }
        }
      }

      // 2. Expand Backward Frontier
      if (backwardQueue.isNotEmpty) {
        final current = backwardQueue.removeFirst();
        final path = backwardVisited[current]!;

        if (forwardVisited.containsKey(current)) {
          return _constructSolution(forwardVisited[current]!, path);
        }

        for (final move in _validMoves) {
          // Pruning: skip moves on the same face as the last backward move
          final lastBwd = path.isEmpty ? null : path.last;
          if (lastBwd != null && move[0] == lastBwd[0]) continue;

          final nextState = List<String>.from(current.split(''));
          applyMoveToState(nextState, move);
          final nextStr = nextState.join('');

          if (!backwardVisited.containsKey(nextStr)) {
            final nextPath = List<String>.from(path)..add(move);
            backwardVisited[nextStr] = nextPath;
            if (forwardVisited.containsKey(nextStr)) {
              return _constructSolution(forwardVisited[nextStr]!, nextPath);
            }
            backwardQueue.add(nextStr);
          }
        }
      }
    }

    // If frontier step budget is exhausted without meeting target state
    AppLogger.warning('Bidirectional A* frontier budget exhausted; returning failure', tag: 'KociembaSolver');
    throw StateError('Bidirectional A* pathfinding search exceeded maximum step budget ($maxSteps steps). State may be unreachable or invalid.');
  }

  List<String> _constructSolution(List<String> forwardMoves, List<String> backwardMoves) {
    final invertedBackward = <String>[];
    for (int i = backwardMoves.length - 1; i >= 0; i--) {
      invertedBackward.add(_invertMove(backwardMoves[i]));
    }
    return [...forwardMoves, ...invertedBackward];
  }

  String _invertMove(String move) {
    if (move.endsWith("'")) return move[0];
    if (move.endsWith("2")) return move;
    return "${move[0]}'";
  }

  static void applyMoveToState(List<String> s, String move) {
    switch (move) {
      case "U":
        // U face (0..8) clockwise rotation
        _rotFace(s, 0);
        // Adjacent layers: F top (18,19,20) <- L top (36,37,38) <- B top (45,46,47) <- R top (9,10,11) <- F top
        _cycle4(s, 18, 36, 45, 9);
        _cycle4(s, 19, 37, 46, 10);
        _cycle4(s, 20, 38, 47, 11);
        break;
      case "U'":
        applyMoveToState(s, "U"); applyMoveToState(s, "U"); applyMoveToState(s, "U");
        break;
      case "U2":
        applyMoveToState(s, "U"); applyMoveToState(s, "U");
        break;
      case "D":
        // D face (27..35) clockwise rotation
        _rotFace(s, 27);
        // Adjacent layers: F bottom (24,25,26) <- R bottom (15,16,17) <- B bottom (51,52,53) <- L bottom (42,43,44) <- F bottom
        _cycle4(s, 24, 15, 51, 42);
        _cycle4(s, 25, 16, 52, 43);
        _cycle4(s, 26, 17, 53, 44);
        break;
      case "D'":
        applyMoveToState(s, "D"); applyMoveToState(s, "D"); applyMoveToState(s, "D");
        break;
      case "D2":
        applyMoveToState(s, "D"); applyMoveToState(s, "D");
        break;
      case "R":
        // R face (9..17) clockwise rotation
        _rotFace(s, 9);
        // Adjacent layers: U (8,5,2) -> B (45,48,51) -> D (35,32,29) -> F (26,23,20) -> U
        _cycle4(s, 8, 45, 35, 26);
        _cycle4(s, 5, 48, 32, 23);
        _cycle4(s, 2, 51, 29, 20);
        break;
      case "R'":
        applyMoveToState(s, "R"); applyMoveToState(s, "R"); applyMoveToState(s, "R");
        break;
      case "R2":
        applyMoveToState(s, "R"); applyMoveToState(s, "R");
        break;
      case "L":
        // L face (36..44) clockwise rotation
        _rotFace(s, 36);
        // Adjacent layers: U (0,3,6) -> F (18,21,24) -> D (33,30,27) -> B (53,50,47) -> U
        _cycle4(s, 0, 18, 33, 53);
        _cycle4(s, 3, 21, 30, 50);
        _cycle4(s, 6, 24, 27, 47);
        break;
      case "L'":
        applyMoveToState(s, "L"); applyMoveToState(s, "L"); applyMoveToState(s, "L");
        break;
      case "L2":
        applyMoveToState(s, "L"); applyMoveToState(s, "L");
        break;
      case "F":
        // F face (18..26) clockwise rotation
        _rotFace(s, 18);
        // Adjacent layers: U (6,7,8) -> R (9,12,15) -> D (29,28,27) -> L (44,41,38) -> U
        _cycle4(s, 6, 9, 29, 44);
        _cycle4(s, 7, 12, 28, 41);
        _cycle4(s, 8, 15, 27, 38);
        break;
      case "F'":
        applyMoveToState(s, "F"); applyMoveToState(s, "F"); applyMoveToState(s, "F");
        break;
      case "F2":
        applyMoveToState(s, "F"); applyMoveToState(s, "F");
        break;
      case "B":
        // B face (45..53) clockwise rotation
        _rotFace(s, 45);
        // Adjacent layers: U (2,1,0) -> L (36,39,42) -> D (33,34,35) -> R (17,14,11) -> U
        _cycle4(s, 2, 36, 33, 17);
        _cycle4(s, 1, 39, 34, 14);
        _cycle4(s, 0, 42, 35, 11);
        break;
      case "B'":
        applyMoveToState(s, "B"); applyMoveToState(s, "B"); applyMoveToState(s, "B");
        break;
      case "B2":
        applyMoveToState(s, "B"); applyMoveToState(s, "B");
        break;
    }
  }

  static void _rotFace(List<String> s, int o) {
    final t = List<String>.from(s.sublist(o, o + 9));
    s[o + 0] = t[6]; s[o + 1] = t[3]; s[o + 2] = t[0];
    s[o + 3] = t[7]; s[o + 4] = t[4]; s[o + 5] = t[1];
    s[o + 6] = t[8]; s[o + 7] = t[5]; s[o + 8] = t[2];
  }

  static void _cycle4(List<String> s, int i1, int i2, int i3, int i4) {
    final tmp = s[i4];
    s[i4] = s[i3];
    s[i3] = s[i2];
    s[i2] = s[i1];
    s[i1] = tmp;
  }
}
