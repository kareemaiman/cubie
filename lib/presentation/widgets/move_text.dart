import '../../core/i18n/translations.dart';
import '../../domain/models/cube_color.dart';

/// Plain-language instructions for one turn in Singmaster notation.
class MoveText {
  static const _faces = {
    'U': ('top', CubeColor.white),
    'D': ('bottom', CubeColor.yellow),
    'F': ('front', CubeColor.green),
    'B': ('back', CubeColor.blue),
    'R': ('right', CubeColor.red),
    'L': ('left', CubeColor.orange),
  };

  /// Which way the hand goes for a clockwise and a counter-clockwise turn
  static const _motion = {
    'U': ('the front row moves to the left', 'the front row moves to the right'),
    'D': ('the front row moves to the right', 'the front row moves to the left'),
    'R': ('push the right side up, away from you', 'pull the right side down, toward you'),
    'L': ('pull the left side down, toward you', 'push the left side up, away from you'),
    'F': ('the top of the front face goes right', 'the top of the front face goes left'),
    'B': ('seen from the front, the back layer\'s top goes left', 'seen from the front, the back layer\'s top goes right'),
  };

  /// e.g. "Turn the right (red) face clockwise: push the right side up, away from you."
  static String describe(String move, Map<CubeColor, CubeColor> colors) {
    if (move.isEmpty) return '';
    final (side, standard) = _faces[move[0]]!;
    final face = tr('{side} ({color}) face', {'side': tr(side), 'color': tr((colors[standard] ?? standard).name)});
    if (move.endsWith('2')) return tr('Turn the {face} halfway: two quarter turns, either direction.', {'face': face});
    final (clockwise, counter) = _motion[move[0]]!;
    return move.endsWith("'")
        ? tr('Turn the {face} counter-clockwise: {hint}.', {'face': face, 'hint': tr(counter)})
        : tr('Turn the {face} clockwise: {hint}.', {'face': face, 'hint': tr(clockwise)});
  }
}
