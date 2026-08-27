import 'cube_color.dart';

/// Represents a single facelet tile on a Rubik's Cube (1 of 54 total).
class Facelet {
  final int index;         // 0 to 53 facelet index
  final CubeColor color;   // Classified sticker color
  final double confidence; // Scanning confidence score (0.0 to 1.0)

  const Facelet({
    required this.index,
    required this.color,
    this.confidence = 1.0,
  });

  /// Singmaster notation char ('U', 'D', 'F', 'B', 'L', 'R')
  String get notation => color.notation;

  /// Copy with modifications
  Facelet copyWith({
    int? index,
    CubeColor? color,
    double? confidence,
  }) {
    return Facelet(
      index: index ?? this.index,
      color: color ?? this.color,
      confidence: confidence ?? this.confidence,
    );
  }

  @override
  String toString() => 'Facelet($index: ${color.notation}, conf: ${confidence.toStringAsFixed(2)})';
}
