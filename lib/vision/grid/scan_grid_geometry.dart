import 'dart:math' as math;
import 'dart:ui';

/// One source of truth for where the scan grid is drawn and sampled
class ScanGridGeometry {
  /// Where the camera preview sits inside [area], given its width / height
  static Rect previewRect(Size area, double previewAspect) {
    final width = math.min(area.width, area.height * previewAspect);
    final height = width / previewAspect;
    return Rect.fromLTWH(
      (area.width - width) / 2,
      (area.height - height) / 2,
      width,
      height,
    );
  }

  /// The 3x3 grid in [area] coordinates, always inside the preview
  static Rect gridRect(Size area, double previewAspect) {
    final preview = previewRect(area, previewAspect);
    final side = math.min(area.width * 0.75, preview.shortestSide * 0.92);
    return Rect.fromCenter(center: preview.center, width: side, height: side);
  }

  /// The grid as fractions (0 to 1) of the preview image
  static Rect gridInPreview(Size area, double previewAspect) {
    final preview = previewRect(area, previewAspect);
    final grid = gridRect(area, previewAspect);
    return Rect.fromLTWH(
      (grid.left - preview.left) / preview.width,
      (grid.top - preview.top) / preview.height,
      grid.width / preview.width,
      grid.height / preview.height,
    );
  }
}
