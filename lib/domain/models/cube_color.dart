/// Represents the 6 standard Rubik's Cube colors and Singmaster face notations.
enum CubeColor {
  white,  // Top / Up (U)
  yellow, // Bottom / Down (D)
  green,  // Front (F)
  blue,   // Back (B)
  orange, // Left (L)
  red     // Right (R)
}

/// Extension helper methods for [CubeColor]
extension CubeColorUtils on CubeColor {
  /// Single character Singmaster representation ('U', 'D', 'F', 'B', 'L', 'R')
  String get notation {
    switch (this) {
      case CubeColor.white:
        return 'U';
      case CubeColor.yellow:
        return 'D';
      case CubeColor.green:
        return 'F';
      case CubeColor.blue:
        return 'B';
      case CubeColor.orange:
        return 'L';
      case CubeColor.red:
        return 'R';
    }
  }

  /// Hex ARGB color code for visual UI rendering
  int get hexValue {
    switch (this) {
      case CubeColor.white:
        return 0xFFFFFFFF;
      case CubeColor.yellow:
        return 0xFFFFD700;
      case CubeColor.green:
        return 0xFF00E676;
      case CubeColor.blue:
        return 0xFF2979FF;
      case CubeColor.orange:
        return 0xFFFF9100;
      case CubeColor.red:
        return 0xFFFF1744;
    }
  }

  /// Parse Singmaster notation char ('U','D','F','B','L','R') or color letter ('W','Y','G','B','O','R') into [CubeColor]
  static CubeColor fromNotation(String notation) {
    switch (notation.toUpperCase()) {
      case 'U':
      case 'W':
        return CubeColor.white;
      case 'D':
      case 'Y':
        return CubeColor.yellow;
      case 'F':
      case 'G':
        return CubeColor.green;
      case 'B':
        return CubeColor.blue;
      case 'L':
      case 'O':
        return CubeColor.orange;
      case 'R':
        return CubeColor.red;
      default:
        throw ArgumentError('Invalid facelet notation: $notation');
    }
  }
}
