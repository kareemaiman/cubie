import 'cube_color.dart';
import 'cubie.dart';

/// Digital Twin model of the physical 3x3 Rubik's Cube.
/// Consists of exactly 26 smaller physical cubies (6 centers, 12 edges, 8 corners) and a core.
class CubeDigitalTwin {
  final List<Cubie> cubies;

  CubeDigitalTwin._(this.cubies) {
    if (cubies.length != 26) {
      throw ArgumentError('CubeDigitalTwin must contain exactly 26 cubies, got ${cubies.length}');
    }
  }

  /// Construct 26 physical cubies from a 54-facelet map (scanned faces U, R, F, D, L, B)
  factory CubeDigitalTwin.fromScannedFaces(
    Map<CubeColor, List<CubeColor>> scannedFaces, {
    Map<CubeColor, CubeColor>? colorMap,
  }) {
    final customU = colorMap?[CubeColor.white] ?? CubeColor.white;
    final customD = colorMap?[CubeColor.yellow] ?? CubeColor.yellow;
    final customF = colorMap?[CubeColor.green] ?? CubeColor.green;
    final customB = colorMap?[CubeColor.blue] ?? CubeColor.blue;
    final customR = colorMap?[CubeColor.red] ?? CubeColor.red;
    final customL = colorMap?[CubeColor.orange] ?? CubeColor.orange;

    final uStickers = scannedFaces[customU] ?? List.filled(9, customU);
    final rStickers = scannedFaces[customR] ?? List.filled(9, customR);
    final fStickers = scannedFaces[customF] ?? List.filled(9, customF);
    final dStickers = scannedFaces[customD] ?? List.filled(9, customD);
    final lStickers = scannedFaces[customL] ?? List.filled(9, customL);
    final bStickers = scannedFaces[customB] ?? List.filled(9, customB);

    final cubieList = <Cubie>[];

    // Iterate over all 3x3x3 grid coordinates (x, y, z in {-1, 0, 1}) excluding core (0,0,0)
    for (int x = -1; x <= 1; x++) {
      for (int y = -1; y <= 1; y++) {
        for (int z = -1; z <= 1; z++) {
          if (x == 0 && y == 0 && z == 0) continue; // Skip core

          final pos = Vector3i(x, y, z);
          final type = Cubie.typeFromPosition(x, y, z);
          final stickers = <Vector3i, CubeColor>{};

          // 1. Top face (U, y = -1): 3x3 grid indexed (z + 1) * 3 + (x + 1)
          if (y == -1) {
            final col = x + 1;
            final row = z + 1;
            final idx = row * 3 + col;
            stickers[const Vector3i(0, -1, 0)] = uStickers[idx];
          }

          // 2. Bottom face (D, y = +1): 3x3 grid indexed (1 - z) * 3 + (x + 1)
          if (y == 1) {
            final col = x + 1;
            final row = 1 - z;
            final idx = row * 3 + col;
            stickers[const Vector3i(0, 1, 0)] = dStickers[idx];
          }

          // 3. Front face (F, z = +1): 3x3 grid indexed (y + 1) * 3 + (x + 1)
          if (z == 1) {
            final col = x + 1;
            final row = y + 1;
            final idx = row * 3 + col;
            stickers[const Vector3i(0, 0, 1)] = fStickers[idx];
          }

          // 4. Back face (B, z = -1): 3x3 grid indexed (y + 1) * 3 + (1 - x)
          if (z == -1) {
            final col = 1 - x;
            final row = y + 1;
            final idx = row * 3 + col;
            stickers[const Vector3i(0, 0, -1)] = bStickers[idx];
          }

          // 5. Right face (R, x = +1): 3x3 grid indexed (y + 1) * 3 + (1 - z)
          if (x == 1) {
            final col = 1 - z;
            final row = y + 1;
            final idx = row * 3 + col;
            stickers[const Vector3i(1, 0, 0)] = rStickers[idx];
          }

          // 6. Left face (L, x = -1): 3x3 grid indexed (y + 1) * 3 + (z + 1)
          if (x == -1) {
            final col = z + 1;
            final row = y + 1;
            final idx = row * 3 + col;
            stickers[const Vector3i(-1, 0, 0)] = lStickers[idx];
          }

          cubieList.add(Cubie(
            position: pos,
            type: type,
            stickers: stickers,
          ));
        }
      }
    }

    return CubeDigitalTwin._(cubieList);
  }

  /// Get center cubies (6 total)
  List<Cubie> get centers => cubies.where((c) => c.type == CubieType.center).toList();

  /// Get edge cubies (12 total)
  List<Cubie> get edges => cubies.where((c) => c.type == CubieType.edge).toList();

  /// Get corner cubies (8 total)
  List<Cubie> get corners => cubies.where((c) => c.type == CubieType.corner).toList();

  /// Validate physical piece color sanity (no opposite colors on same piece).
  /// [oppositePairs] is a set of {color1, color2} sets that are physically opposite faces.
  /// If null, defaults to standard BOY scheme (white/yellow, red/orange, green/blue).
  bool validatePhysicalIntegrity({Set<Set<CubeColor>>? oppositePairs}) {
    final pairs = oppositePairs ?? {
      {CubeColor.white, CubeColor.yellow},
      {CubeColor.red, CubeColor.orange},
      {CubeColor.green, CubeColor.blue},
    };

    bool areOpposite(CubeColor c1, CubeColor c2) {
      final pair = {c1, c2};
      return pairs.any((p) => p.length == pair.length && p.containsAll(pair));
    }

    for (final cubie in cubies) {
      final colorList = cubie.stickers.values.toList();
      // Also check for duplicate colors on the same piece
      if (colorList.toSet().length != colorList.length) return false;
      for (int i = 0; i < colorList.length; i++) {
        for (int j = i + 1; j < colorList.length; j++) {
          if (areOpposite(colorList[i], colorList[j])) {
            return false; // Physical impossibility: opposite colors on same physical cubie
          }
        }
      }
    }

    return true;
  }
}
