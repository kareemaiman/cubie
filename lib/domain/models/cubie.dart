import 'cube_color.dart';

/// Physical classification of a 3x3 Rubik's Cube piece
enum CubieType {
  center, // 1 visible face color (|x| + |y| + |z| = 1)
  edge,   // 2 visible face colors (|x| + |y| + |z| = 2)
  corner, // 3 visible face colors (|x| + |y| + |z| = 3)
}

/// 3D Direction Vector representing facing normals
class Vector3i {
  final int x; // -1 (Left/West), 0, +1 (Right/East)
  final int y; // -1 (Top/Up), 0, +1 (Bottom/Down)
  final int z; // -1 (Back/North), 0, +1 (Front/South)

  const Vector3i(this.x, this.y, this.z);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Vector3i && x == other.x && y == other.y && z == other.z;

  @override
  int get hashCode => x.hashCode ^ y.hashCode ^ z.hashCode;

  @override
  String toString() => '($x, $y, $z)';
}

/// Representation of a single physical cubie block on a 3x3 Rubik's Cube
class Cubie {
  /// Grid coordinate position (x, y, z) in {-1, 0, 1}^3 \ {(0,0,0)}
  final Vector3i position;

  /// Piece type (Center, Edge, or Corner)
  final CubieType type;

  /// Active outer sticker colors mapped by face normal direction vector
  final Map<Vector3i, CubeColor> stickers;

  Cubie({
    required this.position,
    required this.type,
    required this.stickers,
  });

  /// Calculate CubieType from grid coordinates
  static CubieType typeFromPosition(int x, int y, int z) {
    final absSum = x.abs() + y.abs() + z.abs();
    if (absSum == 1) return CubieType.center;
    if (absSum == 2) return CubieType.edge;
    if (absSum == 3) return CubieType.corner;
    throw ArgumentError('Invalid cubie coordinate ($x, $y, $z)');
  }
}
