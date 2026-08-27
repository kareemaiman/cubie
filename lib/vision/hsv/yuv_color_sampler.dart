import 'package:camera/camera.dart';
import '../../core/config/app_config.dart';
import '../../domain/models/cube_color.dart';
import '../consensus/dual_vision_consensus_engine.dart';
import 'hsv_color_segmenter.dart';

/// Converts YUV_420_888 camera image planes into 3x3 facelet [CubeColor] classifications.
/// Includes 90-degree portrait orientation coordinate transform.
class YUVColorSampler {
  /// Extract 9 sticker colors from live [CameraImage]
  static List<CubeColor> sample3x3Grid(
    CameraImage image, {
    Map<CubeColor, List<int>>? customBaselines,
  }) {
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

    final result = <CubeColor>[];

    // Screen grid parameterization from central AppConfig
    final gridStartNormX = AppConfig.getDouble('grid_norm_start');
    final gridStartNormY = AppConfig.getDouble('grid_norm_start');
    final gridNormSize = AppConfig.getDouble('grid_norm_size');
    final cellNormSize = gridNormSize / 3.0;
    final contrastMult = AppConfig.getDouble('contrast_multiplier');

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        // Normalized (0.0 to 1.0) center of current 3x3 grid cell on screen
        final screenNormX = gridStartNormX + (col + 0.5) * cellNormSize;
        final screenNormY = gridStartNormY + (row + 0.5) * cellNormSize;

        // Correct 90-degree back camera rotation mapping for Android portrait mode
        final imgX = (screenNormY * imgWidth).toInt().clamp(0, imgWidth - 1);
        final imgY = ((1.0 - screenNormX) * imgHeight).toInt().clamp(0, imgHeight - 1);

        int sumR = 0, sumG = 0, sumB = 0, count = 0;

        // Sample 5x5 pixel block around transformed center coordinate
        for (int dy = -2; dy <= 2; dy++) {
          for (int dx = -2; dx <= 2; dx++) {
            final px = (imgX + dx).clamp(0, imgWidth - 1);
            final py = (imgY + dy).clamp(0, imgHeight - 1);

            final yIndex = py * yRowStride + px;
            final uIndex = (py ~/ 2) * uRowStride + (px ~/ 2) * uPixelStride;
            final vIndex = (py ~/ 2) * vRowStride + (px ~/ 2) * vPixelStride;

            if (yIndex < yPlane.length && uIndex < uPlane.length && vIndex < vPlane.length) {
              final yVal = yPlane[yIndex] & 0xFF;
              int uVal = uPlane[uIndex] & 0xFF;
              int vVal = vPlane[vIndex] & 0xFF;

              // Fix for Android hardware semi-planar plane memory overlap (NV21 / NV12)
              if (uVal == vVal && uPixelStride > 1) {
                if (uIndex + 1 < uPlane.length) {
                  vVal = uPlane[uIndex + 1] & 0xFF;
                }
              }

              // Standard YUV420 to RGB Conversion
              double rF = (yVal + 1.402 * (vVal - 128));
              double gF = (yVal - 0.344136 * (uVal - 128) - 0.714136 * (vVal - 128));
              double bF = (yVal + 1.772 * (uVal - 128));

              // Apply contrast enhancement (S-curve stretching) centered at 128
              rF = 128.0 + contrastMult * (rF - 128.0);
              gF = 128.0 + contrastMult * (gF - 128.0);
              bF = 128.0 + contrastMult * (bF - 128.0);

              final r = rF.clamp(0.0, 255.0).toInt();
              final g = gF.clamp(0.0, 255.0).toInt();
              final b = bF.clamp(0.0, 255.0).toInt();

              sumR += r;
              sumG += g;
              sumB += b;
              count++;
            }
          }
        }

        final avgR = count > 0 ? (sumR ~/ count) : 255;
        final avgG = count > 0 ? (sumG ~/ count) : 255;
        final avgB = count > 0 ? (sumB ~/ count) : 255;

        final color = DualVisionConsensusEngine.classifyRGB(
          avgR,
          avgG,
          avgB,
          customBaselines: customBaselines,
        );
        result.add(color);
      }
    }

    return result;
  }
}
