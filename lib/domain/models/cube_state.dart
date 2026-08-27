import 'cube_color.dart';
import 'cube_digital_twin.dart';
import 'facelet.dart';

/// Representation of the complete 3x3 Rubik's Cube state (54 facelets).
/// Follows Kociemba standard face ordering: U1..U9, R1..R9, F1..F9, D1..D9, L1..L9, B1..B9.
class CubeState {
  final List<Facelet> facelets;

  /// Private constructor validating 54 total facelets count
  CubeState._(this.facelets) {
    if (facelets.length != 54) {
      throw ArgumentError('CubeState must contain exactly 54 facelets, got ${facelets.length}');
    }
  }

  /// Factory constructor for a standard solved 3x3 Rubik's Cube
  factory CubeState.solved() {
    final list = <Facelet>[];
    int idx = 0;

    final faceOrder = [
      CubeColor.white,  // U (0..8)
      CubeColor.red,    // R (9..17)
      CubeColor.green,  // F (18..26)
      CubeColor.yellow, // D (27..35)
      CubeColor.orange, // L (36..44)
      CubeColor.blue,   // B (45..53)
    ];

    for (final color in faceOrder) {
      for (int i = 0; i < 9; i++) {
        list.add(Facelet(index: idx++, color: color));
      }
    }

    return CubeState._(list);
  }

  /// Create state from a 54-character Singmaster notation string (e.g. "UUUUUUUUURRRRRRRRR...")
  factory CubeState.fromSingmasterString(String notationString) {
    if (notationString.length != 54) {
      throw ArgumentError('Singmaster string must be exactly 54 characters, got ${notationString.length}');
    }

    final list = <Facelet>[];
    for (int i = 0; i < 54; i++) {
      final color = CubeColorUtils.fromNotation(notationString[i]);
      list.add(Facelet(index: i, color: color));
    }
    return CubeState._(list);
  }

  /// Convert current state to 54-character Singmaster notation string
  String toSingmasterString() {
    return facelets.map((f) => f.notation).join();
  }

  /// Count occurrence of each color in the current cube state
  Map<CubeColor, int> getColorCounts() {
    final counts = <CubeColor, int>{
      for (var color in CubeColor.values) color: 0
    };
    for (var facelet in facelets) {
      counts[facelet.color] = (counts[facelet.color] ?? 0) + 1;
    }
    return counts;
  }

  /// Convert 54-facelet list to scanned faces map keyed by face color
  Map<CubeColor, List<CubeColor>> toScannedFacesMap() {
    final map = <CubeColor, List<CubeColor>>{};
    final faceOrder = [
      CubeColor.white,  // U (0..8)
      CubeColor.red,    // R (9..17)
      CubeColor.green,  // F (18..26)
      CubeColor.yellow, // D (27..35)
      CubeColor.orange, // L (36..44)
      CubeColor.blue,   // B (45..53)
    ];

    for (int faceIdx = 0; faceIdx < 6; faceIdx++) {
      final faceColor = faceOrder[faceIdx];
      final stickers = <CubeColor>[];
      for (int i = 0; i < 9; i++) {
        stickers.add(facelets[faceIdx * 9 + i].color);
      }
      map[faceColor] = stickers;
    }
    return map;
  }

  /// Construct 26-cubie Digital Twin from current 54-facelet CubeState
  CubeDigitalTwin toDigitalTwin() {
    return CubeDigitalTwin.fromScannedFaces(toScannedFacesMap());
  }

  /// Determines if the cube is in a fully solved state.
  /// Verifies that all 9 facelets on each of the 6 faces match their respective center sticker color.
  bool get isSolved {
    if (facelets.length != 54) return false;
    for (int face = 0; face < 6; face++) {
      final centerColor = facelets[face * 9 + 4].color;
      for (int i = 0; i < 9; i++) {
        if (facelets[face * 9 + i].color != centerColor) {
          return false;
        }
      }
    }
    return true;
  }
}
