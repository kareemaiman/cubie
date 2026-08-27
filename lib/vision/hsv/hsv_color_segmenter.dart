import 'dart:math' as math;
import '../../domain/models/cube_color.dart';

/// Representation of HSV Color Space (Hue 0-360, Saturation 0-1, Value 0-1)
class HSVColorValue {
  final double hue;        // 0 to 360 degrees
  final double saturation; // 0.0 to 1.0
  final double value;      // 0.0 to 1.0

  const HSVColorValue(this.hue, this.saturation, this.value);

  /// Convert RGB (0-255) to HSVColorValue
  factory HSVColorValue.fromRGB(int r, int g, int b) {
    final rf = r / 255.0;
    final gf = g / 255.0;
    final bf = b / 255.0;

    final maxVal = [rf, gf, bf].reduce((a, b) => a > b ? a : b);
    final minVal = [rf, gf, bf].reduce((a, b) => a < b ? a : b);
    final delta = maxVal - minVal;

    double h = 0.0;
    if (delta > 0) {
      if (maxVal == rf) {
        h = 60 * (((gf - bf) / delta) % 6);
      } else if (maxVal == gf) {
        h = 60 * (((bf - rf) / delta) + 2);
      } else {
        h = 60 * (((rf - gf) / delta) + 4);
      }
    }

    if (h < 0) h += 360;

    final s = maxVal == 0 ? 0.0 : delta / maxVal;
    final v = maxVal;

    return HSVColorValue(h, s, v);
  }
}

/// Resource-efficient Adaptive HSV Color Segmenter
/// Classifies RGB pixel samples into standard Rubik's Cube colors using
/// user-calibrated baseline centroids or calibrated default rules.
class HSVColorSegmenter {
  /// Reference RGB centroids for standard plastic Rubik's Cube stickers
  static const Map<CubeColor, List<int>> _defaultReferenceRGB = {
    CubeColor.white: [255, 255, 255],
    CubeColor.yellow: [255, 220, 0],
    CubeColor.green: [0, 200, 90],
    CubeColor.blue: [0, 100, 240],
    CubeColor.orange: [255, 120, 0],
    CubeColor.red: [230, 20, 40],
  };

  /// Classify HSVColorValue directly into [CubeColor]
  static CubeColor classifyHSV(HSVColorValue hsv) {
    final h = hsv.hue;
    final s = hsv.saturation;
    final v = hsv.value;

    if (s < 0.28 && v > 0.40) return CubeColor.white;
    if (h >= 155 && h < 265) return CubeColor.blue;
    if (h >= 45 && h < 75) return CubeColor.yellow;
    if (h >= 75 && h < 165) return CubeColor.green;
    if (h >= 12 && h < 45) return CubeColor.orange;
    return CubeColor.red;
  }

  /// Classify RGB sample into [CubeColor], supporting optional user-calibrated baselines
  static CubeColor classifyRGB(
    int r,
    int g,
    int b, {
    Map<CubeColor, List<int>>? customBaselines,
  }) {
    // 1. If custom calibrated baselines exist, use adaptive nearest-centroid distance
    if (customBaselines != null && customBaselines.length == 6) {
      return _classifyWithCustomBaselines(r, g, b, customBaselines);
    }

    final hsv = HSVColorValue.fromRGB(r, g, b);
    final h = hsv.hue;
    final s = hsv.saturation;

    final maxVal = [r, g, b].reduce((x, y) => x > y ? x : y);
    final minVal = [r, g, b].reduce((x, y) => x < y ? x : y);
    final channelDelta = maxVal - minVal;

    // 1. High-Contrast White Classification
    if (r > 120 && g > 120 && b > 120 && s < 0.28 && channelDelta < 70) {
      return CubeColor.white;
    }

    // 2. High-Contrast Blue Classification
    if (b > r + 30 && b > 100 && r < 135 && h >= 155 && h < 265) {
      return CubeColor.blue;
    }

    // 3. Crisp Red vs. Orange Discrimination
    if (r > 95 && (h < 45 || h >= 335)) {
      final greenRatio = g / (r == 0 ? 1 : r);
      if (greenRatio >= 0.22 && h >= 14 && h <= 48 && g >= 55) {
        return CubeColor.orange;
      }
      return CubeColor.red;
    }

    // 4. Strict Hue Segment Ranges for Yellow & Green
    if (h >= 45 && h < 75 && s >= 0.35) {
      return CubeColor.yellow;
    }
    if (h >= 75 && h < 165 && s >= 0.30) {
      return CubeColor.green;
    }

    // 5. Fallback: Calibrated Distance Match
    return _findClosestCentroid(r, g, b, _defaultReferenceRGB);
  }

  /// Adaptive classification against user's physical camera calibration
  static CubeColor _classifyWithCustomBaselines(
    int r,
    int g,
    int b,
    Map<CubeColor, List<int>> baselines,
  ) {
    // Check White first by low saturation / channel balance relative to White baseline
    final whiteBase = baselines[CubeColor.white];
    if (whiteBase != null) {
      final hsv = HSVColorValue.fromRGB(r, g, b);
      if (hsv.saturation < 0.22) {
        return CubeColor.white;
      }
    }

    return _findClosestCentroid(r, g, b, baselines);
  }

  static CubeColor _findClosestCentroid(
    int r,
    int g,
    int b,
    Map<CubeColor, List<int>> centroids,
  ) {
    CubeColor closestColor = CubeColor.white;
    double minDistance = double.infinity;

    for (final entry in centroids.entries) {
      final target = entry.value;
      final dr = r - target[0];
      final dg = g - target[1];
      final db = b - target[2];
      
      // Standard perceptual weighted Euclidean color distance
      final rMean = (r + target[0]) / 2.0;
      final distSq = (2 + rMean / 256) * dr * dr +
          4 * dg * dg +
          (2 + (255 - rMean) / 256) * db * db;

      if (distSq < minDistance) {
        minDistance = distSq.toDouble();
        closestColor = entry.key;
      }
    }

    return closestColor;
  }
}
