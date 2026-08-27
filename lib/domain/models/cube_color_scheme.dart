import 'cube_color.dart';

/// Representation of a physical Rubik's Cube color scheme and center arrangement.
/// Auto-detects custom, Western BOY, Japanese, or inverted color schemes dynamically.
class CubeColorScheme {
  final CubeColor topCenter;
  final CubeColor bottomCenter;
  final CubeColor frontCenter;
  final CubeColor backCenter;
  final CubeColor leftCenter;
  final CubeColor rightCenter;

  const CubeColorScheme({
    required this.topCenter,
    required this.bottomCenter,
    required this.frontCenter,
    required this.backCenter,
    required this.leftCenter,
    required this.rightCenter,
  });

  /// Standard Western BOY (Blue-Orange-Yellow) Color Scheme
  factory CubeColorScheme.standardBOY() {
    return const CubeColorScheme(
      topCenter: CubeColor.white,
      bottomCenter: CubeColor.yellow,
      frontCenter: CubeColor.green,
      backCenter: CubeColor.blue,
      leftCenter: CubeColor.orange,
      rightCenter: CubeColor.red,
    );
  }

  /// Auto-detect color scheme from 6 scanned center colors (index 4 of each face matrix)
  factory CubeColorScheme.fromScannedCenters(Map<CubeColor, List<CubeColor>> scannedFaces) {
    CubeColor getCenter(CubeColor faceColor) {
      final stickers = scannedFaces[faceColor];
      if (stickers != null && stickers.length == 9) {
        return stickers[4];
      }
      return faceColor; // Default fallback to face identifier
    }

    return CubeColorScheme(
      topCenter: getCenter(CubeColor.white),
      bottomCenter: getCenter(CubeColor.yellow),
      frontCenter: getCenter(CubeColor.green),
      backCenter: getCenter(CubeColor.blue),
      leftCenter: getCenter(CubeColor.orange),
      rightCenter: getCenter(CubeColor.red),
    );
  }

  /// Returns true if two colors are opposite each other in this color scheme
  bool isOppositePair(CubeColor c1, CubeColor c2) {
    if ((c1 == topCenter && c2 == bottomCenter) || (c1 == bottomCenter && c2 == topCenter)) return true;
    if ((c1 == frontCenter && c2 == backCenter) || (c1 == backCenter && c2 == frontCenter)) return true;
    if ((c1 == leftCenter && c2 == rightCenter) || (c1 == rightCenter && c2 == leftCenter)) return true;
    return false;
  }
}
