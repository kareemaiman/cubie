import 'dart:math';
import '../../domain/models/cube_color.dart';

/// Representation of CIELAB L*a*b* Perceptual Color Space
class LabColorValue {
  final double l; // Lightness (0 to 100)
  final double a; // Green (-) to Red (+)
  final double b; // Blue (-) to Yellow (+)

  const LabColorValue(this.l, this.a, this.b);

  /// Convert RGB (0-255) to CIELAB (D65 illuminant reference)
  factory LabColorValue.fromRGB(int r, int g, int b) {
    // 1. Linearize sRGB channels
    double rL = r / 255.0;
    double gL = g / 255.0;
    double bL = b / 255.0;

    rL = (rL > 0.04045) ? pow((rL + 0.055) / 1.055, 2.4).toDouble() : (rL / 12.92);
    gL = (gL > 0.04045) ? pow((gL + 0.055) / 1.055, 2.4).toDouble() : (gL / 12.92);
    bL = (bL > 0.04045) ? pow((bL + 0.055) / 1.055, 2.4).toDouble() : (bL / 12.92);

    // 2. Convert to CIE XYZ color space
    final x = (rL * 0.4124564 + gL * 0.3575761 + bL * 0.1804375) / 0.95047;
    final y = (rL * 0.2126729 + gL * 0.7151522 + bL * 0.0721750) / 1.00000;
    final z = (rL * 0.0193339 + gL * 0.1191920 + bL * 0.9503041) / 1.08883;

    // 3. Nonlinear transformation for CIELAB
    double fx(double val) => (val > 0.008856) ? pow(val, 1.0 / 3.0).toDouble() : (7.787 * val + 16.0 / 116.0);

    final fX = fx(x);
    final fY = fx(y);
    final fZ = fx(z);

    final cieL = (116.0 * fY - 16.0).clamp(0.0, 100.0);
    final cieA = 500.0 * (fX - fY);
    final cieB = 200.0 * (fY - fZ);

    return LabColorValue(cieL, cieA, cieB);
  }

  /// Calculate CIE76 Delta-E Euclidean perceptual color distance
  double deltaE(LabColorValue other) {
    final dL = l - other.l;
    final dA = a - other.a;
    final dB = b - other.b;
    return sqrt(dL * dL + dA * dA + dB * dB);
  }
}

/// Independent CIELAB Perceptual Color Space Classifier
/// Classifies Rubik's Cube colors based on human eye perception sensitivity and CIE76 Delta-E distance metrics.
class LabColorSegmenter {
  /// Reference LAB centroids for standard Rubik's Cube plastic colors (D65)
  static final Map<CubeColor, LabColorValue> referenceLab = {
    CubeColor.white: LabColorValue.fromRGB(255, 255, 255),
    CubeColor.yellow: LabColorValue.fromRGB(255, 220, 0),
    CubeColor.green: LabColorValue.fromRGB(0, 200, 90),
    CubeColor.blue: LabColorValue.fromRGB(0, 100, 240),
    CubeColor.orange: LabColorValue.fromRGB(255, 120, 0),
    CubeColor.red: LabColorValue.fromRGB(230, 20, 40),
  };

  /// Classify RGB sample using CIELAB Delta-E minimum perceptual distance
  static CubeColor classifyRGB(int r, int g, int b) {
    final sampleLab = LabColorValue.fromRGB(r, g, b);

    // Explicit White threshold rule in LAB (high Lightness L*, neutral chromaticity a* & b* near zero)
    if (sampleLab.l > 82.0 && sampleLab.a.abs() < 12.0 && sampleLab.b.abs() < 18.0) {
      return CubeColor.white;
    }

    // Minimum CIE76 Delta-E perceptual distance matching
    CubeColor bestColor = CubeColor.white;
    double minDeltaE = double.infinity;

    for (final entry in referenceLab.entries) {
      final dist = sampleLab.deltaE(entry.value);
      if (dist < minDeltaE) {
        minDeltaE = dist;
        bestColor = entry.key;
      }
    }

    // High-Precision CIELAB Chromatic Ratio Discrimination for Orange vs Red
    // b* represents Yellow component (+b*). Orange requires distinct green presence (g/r >= 0.20) and high b*/a* ratio (>= 0.45)
    if ((bestColor == CubeColor.red || bestColor == CubeColor.orange) && sampleLab.a > 15.0) {
      final greenRatio = g / (r == 0 ? 1 : r);
      final ratio = sampleLab.b / sampleLab.a;
      if (greenRatio >= 0.20 && (ratio >= 0.45 || sampleLab.b >= 35.0)) {
        return CubeColor.orange;
      } else {
        return CubeColor.red;
      }
    }

    return bestColor;
  }

  /// Calculate Delta-E distance from RGB sample to a target CubeColor reference
  static double getDeltaEToColor(int r, int g, int b, CubeColor targetColor) {
    final sampleLab = LabColorValue.fromRGB(r, g, b);
    final ref = referenceLab[targetColor] ?? LabColorValue.fromRGB(255, 255, 255);
    return sampleLab.deltaE(ref);
  }
}
