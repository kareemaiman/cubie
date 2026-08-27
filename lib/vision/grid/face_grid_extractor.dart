import '../../domain/models/cube_color.dart';
import '../consensus/dual_vision_consensus_engine.dart';
import '../interfaces/vision_engine.dart';

/// Concrete implementation of [CubeVisionEngine] using 3x3 grid sampling and HSV segmentation.
class FaceGridExtractor implements CubeVisionEngine {
  @override
  List<CubeColor> extractFaceletColors(
    List<int> rgbBuffer,
    int imageWidth,
    int imageHeight,
    FrameBounds gridArea,
  ) {
    if (rgbBuffer.length < imageWidth * imageHeight * 3) {
      // Fallback default facelet colors if buffer is incomplete
      return List.filled(9, CubeColor.white);
    }

    final colors = <CubeColor>[];

    // Divide gridArea into 3x3 grid tiles
    final cellW = gridArea.width / 3.0;
    final cellH = gridArea.height / 3.0;

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        // Calculate center pixel coordinate for current tile
        final centerX = (gridArea.x + (col + 0.5) * cellW).clamp(0.0, imageWidth - 1.0).toInt();
        final centerY = (gridArea.y + (row + 0.5) * cellH).clamp(0.0, imageHeight - 1.0).toInt();

        // Sample 3x3 pixel neighborhood around center to reduce glare noise
        int sumR = 0, sumG = 0, sumB = 0, count = 0;

        for (int dy = -1; dy <= 1; dy++) {
          for (int dx = -1; dx <= 1; dx++) {
            final px = (centerX + dx).clamp(0, imageWidth - 1);
            final py = (centerY + dy).clamp(0, imageHeight - 1);
            final idx = (py * imageWidth + px) * 3;

            if (idx + 2 < rgbBuffer.length) {
              sumR += rgbBuffer[idx];
              sumG += rgbBuffer[idx + 1];
              sumB += rgbBuffer[idx + 2];
              count++;
            }
          }
        }

        final avgR = count > 0 ? (sumR / count).round() : 255;
        final avgG = count > 0 ? (sumG / count).round() : 255;
        final avgB = count > 0 ? (sumB / count).round() : 255;

        final color = DualVisionConsensusEngine.classifyRGB(avgR, avgG, avgB);
        colors.add(color);
      }
    }

    return colors;
  }
}
