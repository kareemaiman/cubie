import 'dart:ui';
import 'package:camera/camera.dart';

/// Reads the RGB color of each cell of a 3x3 grid from a YUV_420_888 frame.
/// Includes 90-degree portrait orientation coordinate transform.
class YUVColorSampler {
  /// Pixels sampled from the center to each side of a patch
  static const int _steps = 4;

  /// Nine RGB readings, row by row, for [grid] given as fractions of the
  /// portrait preview. Each is a median, which ignores glare spots and edges.
  static List<List<int>> sampleGrid(CameraImage image, Rect grid) {
    final imgWidth = image.width;
    final imgHeight = image.height;

    final yPlane = image.planes[0].bytes;
    final uPlane = image.planes[1].bytes;
    final vPlane = image.planes[2].bytes;

    final yRowStride = image.planes[0].bytesPerRow;
    final uRowStride = image.planes[1].bytesPerRow;
    final uPixelStride = image.planes[1].bytesPerPixel ?? 2;
    final vRowStride = image.planes[2].bytesPerRow;
    final vPixelStride = image.planes[2].bytesPerPixel ?? 2;

    // The patch covers the middle third or so of a cell
    final radius = grid.width / 3.0 * imgHeight * 0.18;

    final result = <List<int>>[];

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        final screenNormX = grid.left + (col + 0.5) * grid.width / 3.0;
        final screenNormY = grid.top + (row + 0.5) * grid.height / 3.0;

        // Correct 90-degree back camera rotation mapping for Android portrait mode
        final imgX = screenNormY * imgWidth;
        final imgY = (1.0 - screenNormX) * imgHeight;

        final reds = <int>[], greens = <int>[], blues = <int>[];

        for (int dy = -_steps; dy <= _steps; dy++) {
          for (int dx = -_steps; dx <= _steps; dx++) {
            final px = (imgX + dx * radius / _steps).toInt().clamp(0, imgWidth - 1);
            final py = (imgY + dy * radius / _steps).toInt().clamp(0, imgHeight - 1);

            final yIndex = py * yRowStride + px;
            final uIndex = (py ~/ 2) * uRowStride + (px ~/ 2) * uPixelStride;
            final vIndex = (py ~/ 2) * vRowStride + (px ~/ 2) * vPixelStride;

            if (yIndex >= yPlane.length || uIndex >= uPlane.length || vIndex >= vPlane.length) {
              continue;
            }

            final yVal = yPlane[yIndex];
            final uVal = uPlane[uIndex];
            int vVal = vPlane[vIndex];

            // Fix for Android hardware semi-planar plane memory overlap (NV21 / NV12)
            if (uVal == vVal && uPixelStride > 1 && uIndex + 1 < uPlane.length) {
              vVal = uPlane[uIndex + 1];
            }

            // Standard YUV420 to RGB Conversion
            reds.add((yVal + 1.402 * (vVal - 128)).round().clamp(0, 255));
            greens.add((yVal - 0.344136 * (uVal - 128) - 0.714136 * (vVal - 128)).round().clamp(0, 255));
            blues.add((yVal + 1.772 * (uVal - 128)).round().clamp(0, 255));
          }
        }

        result.add([_median(reds), _median(greens), _median(blues)]);
      }
    }

    return result;
  }

  static int _median(List<int> values) =>
      values.isEmpty ? 0 : (values..sort())[values.length ~/ 2];
}
