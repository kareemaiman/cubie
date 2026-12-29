/// Turns on a cube written as 54 face letters in URFDLB order.
class FaceletMoves {
  static const faces = 'URFDLB';
  static final List<String> all = [for (final f in faces.split('')) ...[f, "$f'", '${f}2']];

  /// Position of every facelet's piece: x right, y down, z front.
  static final List<(int, int, int)> _positions = [
    for (var i = 0; i < 54; i++) _place(i).$1,
  ];

  static ((int, int, int), (int, int, int)) _place(int index) {
    final row = (index % 9) ~/ 3, col = index % 3;
    return switch (faces[index ~/ 9]) {
      'U' => ((col - 1, -1, row - 1), (0, -1, 0)),
      'R' => ((1, row - 1, 1 - col), (1, 0, 0)),
      'F' => ((col - 1, row - 1, 1), (0, 0, 1)),
      'D' => ((col - 1, 1, 1 - row), (0, 1, 0)),
      'L' => ((-1, row - 1, col - 1), (-1, 0, 0)),
      _ => ((1 - col, row - 1, -1), (0, 0, -1)),
    };
  }

  static final Map<String, List<int>> _quarter = {
    for (final face in faces.split('')) face: _quarterTurn(face),
  };

  /// `result[i]` is the facelet that a clockwise turn brings to position i.
  static List<int> _quarterTurn(String face) {
    final places = [for (var i = 0; i < 54; i++) _place(i)];
    (int, int, int) rotate((int, int, int) v) {
      final (x, y, z) = v;
      return switch (face) {
        'U' => (-z, y, x),
        'D' => (z, y, -x),
        'R' => (x, -z, y),
        'L' => (x, z, -y),
        'F' => (-y, x, z),
        _ => (y, -x, z),
      };
    }

    bool onLayer((int, int, int) p) => switch (face) {
          'U' => p.$2 == -1,
          'D' => p.$2 == 1,
          'R' => p.$1 == 1,
          'L' => p.$1 == -1,
          'F' => p.$3 == 1,
          _ => p.$3 == -1,
        };

    final result = List.generate(54, (i) => i);
    for (var from = 0; from < 54; from++) {
      final (position, normal) = places[from];
      if (!onLayer(position)) continue;
      final moved = (rotate(position), rotate(normal));
      result[places.indexWhere((p) => p == moved)] = from;
    }
    return result;
  }

  static List<int> permutation(List<String> moves) {
    var result = List.generate(54, (i) => i);
    for (final move in moves) {
      final turns = move.endsWith('2') ? 2 : (move.endsWith("'") ? 3 : 1);
      for (var t = 0; t < turns; t++) {
        final quarter = _quarter[move[0]]!;
        result = [for (var i = 0; i < 54; i++) result[quarter[i]]];
      }
    }
    return result;
  }

  static String permute(String state, List<int> permutation) =>
      String.fromCharCodes([for (final from in permutation) state.codeUnitAt(from)]);

  static String applyAll(String state, List<String> moves) => permute(state, permutation(moves));

  /// Facelet indices of each piece with [count] stickers whose home faces match.
  /// The sticker on U or D, if any, comes first.
  static List<List<int>> pieces(int count, bool Function(Set<String> faces) matches) {
    final byPosition = <(int, int, int), List<int>>{};
    for (var i = 0; i < 54; i++) {
      byPosition.putIfAbsent(_positions[i], () => []).add(i);
    }
    int rank(int i) => 'UD'.contains(faces[i ~/ 9]) ? 0 : 1;
    return [
      for (final piece in byPosition.values)
        if (piece.length == count && matches({for (final i in piece) faces[i ~/ 9]}))
          piece..sort((a, b) => rank(a).compareTo(rank(b))),
    ];
  }

  /// Blanks every sticker that does not matter for bringing [goal] home. A goal
  /// naming only one sticker of a piece cares only where that color faces.
  static String mask(String state, List<int> goal) {
    final wanted = goal.toSet();
    final result = List.filled(54, '.');
    for (final size in [1, 2, 3]) {
      for (final home in pieces(size, (_) => true)) {
        final asked = home.where(wanted.contains).toList();
        if (asked.isEmpty) continue;
        final colors = {for (final i in home) faces[i ~/ 9]};
        for (final current in pieces(size, (_) => true)) {
          final here = {for (final i in current) state[i]};
          final whole = asked.length == home.length;
          for (final i in current) {
            final sticker = state[i];
            if (whole && here.length == colors.length && here.containsAll(colors)) result[i] = sticker;
            if (!whole && asked.any((a) => faces[a ~/ 9] == sticker)) result[i] = sticker;
          }
        }
      }
    }
    return result.join();
  }

  /// Cancels and joins consecutive turns of the same face.
  static List<String> simplify(List<String> moves) {
    int amount(String m) => m.endsWith('2') ? 2 : (m.endsWith("'") ? 3 : 1);
    final result = <String>[];
    for (final move in moves) {
      var total = amount(move);
      if (result.isNotEmpty && result.last[0] == move[0]) total += amount(result.removeLast());
      final suffix = const ['', '', '2', "'"][total % 4];
      if (total % 4 != 0) result.add('${move[0]}$suffix');
    }
    return result;
  }

  /// The same cube held upside down, front face still in front (D swaps with U
  /// and R with L).
  static String upsideDown(String state) {
    const swapped = {'U': 'D', 'D': 'U', 'R': 'L', 'L': 'R', 'F': 'F', 'B': 'B'};
    return [
      for (var face = 0; face < 6; face++)
        for (var i = 0; i < 9; i++) swapped[state[faces.indexOf(swapped[faces[face]]!) * 9 + 8 - i]]!,
    ].join();
  }
}
