import '../../domain/models/cube_color.dart';

/// Contract for frame sampling bounds
class FrameBounds {
  final double x;
  final double y;
  final double width;
  final double height;

  const FrameBounds({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });
}

/// Abstract contract for camera vision and color classifier engines.
abstract class CubeVisionEngine {
  /// Process raw RGB pixel buffer for a single face frame and return 9 sticker colors
  List<CubeColor> extractFaceletColors(
    List<int> rgbBuffer,
    int imageWidth,
    int imageHeight,
    FrameBounds gridArea,
  );
}
