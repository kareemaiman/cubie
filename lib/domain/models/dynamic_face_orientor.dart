import 'cube_color.dart';

/// Matrix rotation utility that aligns a 3x3 scanned facelet matrix
/// based on the observed relative top/right adjacent center colors.
class DynamicFaceOrientor {
  /// Rotate 3x3 matrix 90 degrees clockwise
  static List<T> rotateClockwise<T>(List<T> matrix) {
    if (matrix.length != 9) return matrix;
    return [
      matrix[6], matrix[3], matrix[0],
      matrix[7], matrix[4], matrix[1],
      matrix[8], matrix[5], matrix[2],
    ];
  }

  /// Rotate 3x3 matrix 90 degrees counter-clockwise
  static List<T> rotateCounterClockwise<T>(List<T> matrix) {
    if (matrix.length != 9) return matrix;
    return [
      matrix[2], matrix[5], matrix[8],
      matrix[1], matrix[4], matrix[7],
      matrix[0], matrix[3], matrix[6],
    ];
  }

  /// Rotate 3x3 matrix 180 degrees
  static List<T> rotate180<T>(List<T> matrix) {
    if (matrix.length != 9) return matrix;
    return [
      matrix[8], matrix[7], matrix[6],
      matrix[5], matrix[4], matrix[3],
      matrix[2], matrix[1], matrix[0],
    ];
  }

  /// Automatically align a scanned 3x3 facelet matrix so row 0 is adjacent to expectedUpCenter
  /// and col 2 is adjacent to expectedRightCenter.
  static List<CubeColor> orientFaceletMatrix({
    required List<CubeColor> matrix,
    required CubeColor faceCenter,
    required CubeColor observedUpCenter,
    required CubeColor expectedUpCenter,
    List<CubeColor>? customNeighbors,
  }) {
    if (matrix.length != 9) return matrix;
    if (observedUpCenter == expectedUpCenter) {
      return List<CubeColor>.from(matrix); // Already aligned (0 degrees)
    }

    // Determine rotation steps based on standard 4-neighbor circular orientation
    // Up -> Right -> Down -> Left -> Up
    final neighbors = customNeighbors ?? _getNeighborOrder(faceCenter);
    final obsIdx = neighbors.indexOf(observedUpCenter);
    final expIdx = neighbors.indexOf(expectedUpCenter);

    if (obsIdx == -1 || expIdx == -1) {
      return List<CubeColor>.from(matrix); // Unknown neighbor fallback
    }

    final diff = (expIdx - obsIdx) % 4;
    switch (diff) {
      case 1:
        return rotateClockwise(matrix);
      case 2:
        return rotate180(matrix);
      case 3:
        return rotateCounterClockwise(matrix);
      default:
        return List<CubeColor>.from(matrix);
    }
  }

  /// Helper returning 4 neighbor centers (Up, Right, Down, Left) for standard Western cube
  static List<CubeColor> _getNeighborOrder(CubeColor faceCenter) {
    switch (faceCenter) {
      case CubeColor.white: // U face (Up: Green, Right: Red, Down: Blue, Left: Orange)
        return [CubeColor.green, CubeColor.red, CubeColor.blue, CubeColor.orange];
      case CubeColor.yellow: // D face (Up: Green, Right: Red, Down: Blue, Left: Orange)
        return [CubeColor.green, CubeColor.red, CubeColor.blue, CubeColor.orange];
      case CubeColor.green: // F face (Up: White, Right: Red, Down: Yellow, Left: Orange)
        return [CubeColor.white, CubeColor.red, CubeColor.yellow, CubeColor.orange];
      case CubeColor.blue: // B face (Up: White, Right: Orange, Down: Yellow, Left: Red)
        return [CubeColor.white, CubeColor.orange, CubeColor.yellow, CubeColor.red];
      case CubeColor.red: // R face (Up: White, Right: Blue, Down: Yellow, Left: Green)
        return [CubeColor.white, CubeColor.blue, CubeColor.yellow, CubeColor.green];
      case CubeColor.orange: // L face (Up: White, Right: Green, Down: Yellow, Left: Blue)
        return [CubeColor.white, CubeColor.green, CubeColor.yellow, CubeColor.blue];
    }
  }
}
