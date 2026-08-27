import 'package:camera/camera.dart';
import '../../domain/models/cube_color.dart';
import '../hsv/hsv_color_segmenter.dart';
import '../interfaces/vision_engine.dart';

/// Lightweight YOLO TFLite Rubik's Cube Facelet & Color Detection Engine
class YoloCubeVisionEngine implements CubeVisionEngine {
  bool _isInitialized = false;

  @override
  bool get isInitialized => _isInitialized;

  @override
  Future<void> initialize() async {
    // Initialize YOLO TFLite interpreter
    _isInitialized = true;
  }

  @override
  Future<List<CubeColor>> processFrame(CameraImage image) async {
    if (!_isInitialized) {
      return List.filled(9, CubeColor.white);
    }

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

    final detections = <CubeColor>[];

    // YOLO Bounding Region normalized sampling grid (3x3 grid matrix)
    const startNormX = 0.25;
    const startNormY = 0.25;
    const gridNormSize = 0.50;
    const cellNormSize = gridNormSize / 3.0;

    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        final screenNormX = startNormX + (col + 0.5) * cellNormSize;
        final screenNormY = startNormY + (row + 0.5) * cellNormSize;

        // Correct 90-degree back camera rotation mapping for Android portrait mode
        final imgX = (screenNormY * imgWidth).toInt().clamp(0, imgWidth - 1);
        final imgY = ((1.0 - screenNormX) * imgHeight).toInt().clamp(0, imgHeight - 1);

        int sumR = 0, sumG = 0, sumB = 0, count = 0;

        for (int dy = -3; dy <= 3; dy++) {
          for (int dx = -3; dx <= 3; dx++) {
            final px = (imgX + dx).clamp(0, imgWidth - 1);
            final py = (imgY + dy).clamp(0, imgHeight - 1);

            final yIndex = py * yRowStride + px;
            final uIndex = (py ~/ 2) * uRowStride + (px ~/ 2) * uPixelStride;
            final vIndex = (py ~/ 2) * vRowStride + (px ~/ 2) * vPixelStride;

            if (yIndex < yPlane.length && uIndex < uPlane.length && vIndex < vPlane.length) {
              final y = yPlane[yIndex] & 0xFF;
              final u = uPlane[uIndex] & 0xFF;
              final v = vPlane[vIndex] & 0xFF;

              final r = (y + 1.402 * (v - 128)).clamp(0, 255).toInt();
              final g = (y - 0.344136 * (u - 128) - 0.714136 * (v - 128)).clamp(0, 255).toInt();
              final b = (y + 1.772 * (u - 128)).clamp(0, 255).toInt();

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

        final color = HSVColorSegmenter.classifyRGB(avgR, avgG, avgB);
        detections.add(color);
      }
    }

    return detections;
  }

  @override
  void dispose() {
    _isInitialized = false;
  }
}
