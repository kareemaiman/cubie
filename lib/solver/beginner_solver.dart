import 'dart:collection';

import 'facelet_moves.dart';
import '../core/i18n/translations.dart';

/// A short group of turns with one purpose, e.g. placing one corner.
class SolveSegment {
  final String label;
  final List<String> moves;
  const SolveSegment(this.label, this.moves);
}

/// One stage of the layer-by-layer method.
class SolveStage {
  final String title;
  final String goal;
  final String howTo;
  final List<SolveSegment> segments;
  const SolveStage(this.title, this.goal, this.howTo, this.segments);

  List<String> get moves => [for (final segment in segments) ...segment.moves];
}

/// Solves a cube the way a beginner would, one layer at a time.
///
/// The cube is a 54-letter string in URFDLB order. The first layer is D and the
/// last layer is U, so the caller holds the cube with the first color down.
/// Each stage searches short sequences of turns until its own pieces are home,
/// ignoring every other sticker, which keeps the search small.
class BeginnerSolver {
  static final Map<String, List<String>> _turns = {
    for (final move in FaceletMoves.all) move: [move],
  };

  static final Map<String, List<String>> _topTurns = {
    'Turn the top layer': ['U'],
    'Turn the top layer back': ["U'"],
    'Turn the top layer halfway': ['U2'],
  };

  List<SolveStage> solve(String cube) {
    var state = cube;

    SolveStage stage(String title, String goal, String howTo, List<SolveSegment> segments) =>
        SolveStage(title, goal, howTo, segments);

    /// Adds one target at a time, keeping the earlier ones in place.
    List<SolveSegment> reach(
      List<List<int>> targets,
      Map<String, List<String>> options, {
      Set<int> Function(List<int> target)? keep,
      List<int> alreadySolved = const [],
      String Function(List<int> target, String option)? label,
    }) {
      final segments = <SolveSegment>[];
      final goal = <int>[...alreadySolved];
      for (final target in targets) {
        goal.addAll(keep?.call(target) ?? target.toSet());
        final found = _search(state, goal, options);
        for (final option in found) {
          final moves = options[option]!;
          state = FaceletMoves.applyAll(state, moves);
          segments.add(SolveSegment(label?.call(target, option) ?? option, moves));
        }
      }
      return _merged(segments);
    }

    final bottomEdges = FaceletMoves.pieces(2, (faces) => faces.contains('D'));
    final bottomCorners = FaceletMoves.pieces(3, (faces) => faces.contains('D'));
    final middleEdges = FaceletMoves.pieces(2, (faces) => !faces.contains('U') && !faces.contains('D'));
    final topEdges = FaceletMoves.pieces(2, (faces) => faces.contains('U'));
    final topCorners = FaceletMoves.pieces(3, (faces) => faces.contains('U'));
    List<int> flat(List<List<int>> pieces) => [for (final piece in pieces) ...piece];

    final cross = stage(
      'Bottom cross',
      'Put the four edges of the bottom color around the bottom center.',
      'Each edge must also match the center beside it. This step is free-form: follow the turns and watch one edge travel to its place.',
      reach(bottomEdges, _turns, label: (_, __) => 'Place the next cross edge'),
    );

    final corners = stage(
      'Bottom corners',
      'Finish the whole bottom layer.',
      'The trigger is four turns: side up, top to the left, side down, top to the right. Repeat it until the corner drops in the right way round.',
      reach(
        bottomCorners,
        {..._topTurns, ..._rotations('Corner trigger', "R U R' U'"), ..._rotations('Reverse trigger', "U R U' R'")},
        alreadySolved: flat(bottomEdges),
      ),
    );

    final middle = stage(
      'Middle layer',
      'Place the four edges between the side centers.',
      'Turn the top until the edge lines up with its front color, then insert it to the right or to the left.',
      reach(
        middleEdges,
        {
          ..._topTurns,
          ..._rotations('Insert edge to the right', "U R U' R' U' F' U F"),
          ..._rotations('Insert edge to the left', "U' L' U L U F U' F'"),
        },
        alreadySolved: [...flat(bottomEdges), ...flat(bottomCorners)],
      ),
    );

    final firstTwoLayers = [...flat(bottomEdges), ...flat(bottomCorners), ...flat(middleEdges)];
    final topEdgeStickers = [for (final piece in topEdges) piece.first];
    final topCornerStickers = [for (final piece in topCorners) piece.first];

    final topCross = stage(
      'Top cross',
      'Show the top color on all four top edges.',
      'Hold the cube still and repeat this pattern. It flips top edges and leaves the two finished layers alone.',
      reach(
        [topEdgeStickers],
        {..._topTurns, ..._rotations('Cross pattern', "F R U R' U' F'")},
        alreadySolved: firstTwoLayers,
      ),
    );

    final topFace = stage(
      'Top face',
      'Turn the whole top face into the top color.',
      'This is the "Sune". Line up the top layer as shown, run it, and repeat until the top is one color.',
      reach(
        [topCornerStickers],
        {..._topTurns, ..._rotations('Sune', "R U R' U R U2 R'")},
        alreadySolved: [...firstTwoLayers, ...topEdgeStickers],
      ),
    );

    final cornerPlaces = stage(
      'Top corners',
      'Move the top corners to their correct places.',
      'The corner swap moves three corners at once and keeps the top face one color.',
      reach(
        [flat(topCorners)],
        {..._topTurns, ..._rotations('Corner swap', "R' F R' B2 R F' R' B2 R2")},
        alreadySolved: [...firstTwoLayers, ...topEdgeStickers],
      ),
    );

    final lastEdges = stage(
      'Top edges',
      'Cycle the last edges home to finish the cube.',
      'The edge cycle moves three edges and nothing else. You may need it twice.',
      reach(
        [flat(topEdges)],
        _rotations('Edge cycle', "R U' R U R U R U' R' U' R2"),
        alreadySolved: [...firstTwoLayers, ...flat(topCorners)],
      ),
    );

    return [cross, corners, middle, topCross, topFace, cornerPlaces, lastEdges];
  }

  /// [sequence] as it is, and as done from each of the other three sides.
  static Map<String, List<String>> _rotations(String name, String sequence) {
    const next = {'F': 'R', 'R': 'B', 'B': 'L', 'L': 'F'};
    const sides = ['front', 'right', 'back', 'left'];
    var moves = sequence.split(' ');
    final result = <String, List<String>>{};
    for (final side in sides) {
      result[tr('{name}, {side} side facing you', {'name': tr(name), 'side': tr(side)})] = moves;
      moves = [for (final m in moves) '${next[m[0]] ?? m[0]}${m.substring(1)}'];
    }
    return result;
  }

  /// Breadth-first search for the fewest options that bring [goal] home.
  List<String> _search(String start, List<int> goal, Map<String, List<String>> options) {
    final initial = FaceletMoves.mask(start, goal);
    bool done(String state) => goal.every((i) => state[i] == FaceletMoves.faces[i ~/ 9]);
    if (done(initial)) return const [];

    final permutations = {for (final e in options.entries) e.key: FaceletMoves.permutation(e.value)};
    final seen = <String>{initial};
    final queue = Queue<(String, List<String>)>()..add((initial, const []));
    while (queue.isNotEmpty) {
      final (state, path) = queue.removeFirst();
      for (final entry in permutations.entries) {
        final next = FaceletMoves.permute(state, entry.value);
        if (!seen.add(next)) continue;
        if (done(next)) return [...path, entry.key];
        queue.add((next, [...path, entry.key]));
      }
    }
    throw StateError('This cube cannot be solved layer by layer: check its colors');
  }

  /// Joins neighbouring turns of one face, within a segment and across segments
  /// that share a label (e.g. two top turns in a row).
  static List<SolveSegment> _merged(List<SolveSegment> segments) {
    final result = <SolveSegment>[];
    for (final segment in segments) {
      final join = result.isNotEmpty && result.last.label == segment.label;
      final moves = FaceletMoves.simplify([if (join) ...result.removeLast().moves, ...segment.moves]);
      if (moves.isNotEmpty) result.add(SolveSegment(segment.label, moves));
    }
    return result;
  }
}
