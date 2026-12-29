import 'package:cuber/cuber.dart' as c;
import 'cube_color.dart';

/// Difficulty mastery levels for Rubik's Cube solving algorithms
enum AlgorithmLevel {
  beginner,     // Layer-by-Layer (LBL) method
  intermediate, // 2-Look CFOP (F2L basics, 2-Look OLL, 2-Look PLL)
  advanced,     // Full CFOP (Full PLL, Full OLL, Speed Triggers)
}

/// Represents a single Rubik's Cube algorithm, its metadata, and execution guidance
class CubeAlgorithm {
  final String id;
  final String name;
  final AlgorithmLevel level;
  final String category; // e.g. "First Layer", "2-Look OLL", "PLL", "Speed Trigger"
  final List<String> moves;
  final String description;
  final String recognitionPattern;
  final String fingerTricksTips;
  final List<String>? customSetupMoves;

  const CubeAlgorithm({
    required this.id,
    required this.name,
    required this.level,
    required this.category,
    required this.moves,
    required this.description,
    required this.recognitionPattern,
    required this.fingerTricksTips,
    this.customSetupMoves,
  });

  factory CubeAlgorithm.fromJson(Map<String, dynamic> json) => CubeAlgorithm(
        id: json['id'] as String,
        name: json['name'] as String,
        level: AlgorithmLevel.values.byName(json['level'] as String),
        category: json['category'] as String,
        moves: List<String>.from(json['moves'] as List),
        description: json['description'] as String,
        recognitionPattern: json['recognitionPattern'] as String,
        fingerTricksTips: json['fingerTricksTips'] as String,
        customSetupMoves: (json['customSetupMoves'] as List?)?.cast<String>(),
      );

  /// Move sequence formatted as a single string (e.g. "R U R' U'")
  String get moveSequenceString => moves.join(' ');

  /// Number of moves in the algorithm
  int get moveCount => moves.length;

  /// Calculate the starting 6-face state such that applying [moves] resolves the case
  Map<CubeColor, List<CubeColor>> getInitialSetupFaces() {
    // If explicit setup moves are provided, use them; otherwise invert the algorithm moves
    final setupList = customSetupMoves ?? _invertMoves(moves);
    
    // Start with a standard solved cube
    var cube = c.Cube.solved;

    // Apply setup moves to scramble the solved cube into the pre-algorithm state
    for (final moveStr in setupList) {
      final moveEnum = c.Move.values.firstWhere(
        (m) => m.toString() == moveStr,
        orElse: () => c.Move.values.first,
      );
      cube = cube.move(moveEnum);
    }

    // Convert 54-char Singmaster string/definition back to Map<CubeColor, List<CubeColor>>
    final def = cube.definition;
    return _singmasterStringToFaces(def);
  }

  /// Invert a move sequence (reverse order and invert directions)
  static List<String> _invertMoves(List<String> original) {
    final inverted = <String>[];
    for (int i = original.length - 1; i >= 0; i--) {
      final m = original[i];
      if (m.endsWith("'")) {
        // R' -> R, U' -> U
        inverted.add(m.substring(0, m.length - 1));
      } else if (m.endsWith("2")) {
        // R2 -> R2
        inverted.add(m);
      } else {
        // R -> R', U -> U'
        inverted.add("$m'");
      }
    }
    return inverted;
  }

  /// Convert 54 Singmaster characters to Map<CubeColor, List<CubeColor>>
  static Map<CubeColor, List<CubeColor>> _singmasterStringToFaces(String s) {
    const scanOrder = [
      CubeColor.white,  // U: 0..8
      CubeColor.red,    // R: 9..17
      CubeColor.green,  // F: 18..26
      CubeColor.yellow, // D: 27..35
      CubeColor.orange, // L: 36..44
      CubeColor.blue,   // B: 45..53
    ];

    final result = <CubeColor, List<CubeColor>>{};
    for (int faceIdx = 0; faceIdx < 6; faceIdx++) {
      final faceColor = scanOrder[faceIdx];
      final stickers = <CubeColor>[];
      final start = faceIdx * 9;
      for (int i = 0; i < 9; i++) {
        final char = s[start + i];
        stickers.add(CubeColorUtils.fromNotation(char));
      }
      result[faceColor] = stickers;
    }
    return result;
  }
}
