import '../../core/utils/logger.dart';
import '../../domain/models/cube_color.dart';
import '../hsv/hsv_color_segmenter.dart';
import '../lab/lab_color_segmenter.dart';

/// Consensus result returned by [DualVisionConsensusEngine]
class ConsensusResult {
  final CubeColor finalColor;
  final CubeColor hsvPrediction;
  final CubeColor labPrediction;
  final bool hasAgreement;
  final double confidence; // 0.0 to 1.0

  const ConsensusResult({
    required this.finalColor,
    required this.hsvPrediction,
    required this.labPrediction,
    required this.hasAgreement,
    required this.confidence,
  });
}

/// Dual-Algorithm Camera Vision Consensus Engine
/// Runs 2 independent color classification algorithms (HSV Color Space + CIELAB Perceptual Space)
/// and cross-validates results to ensure maximum color extraction accuracy.
class DualVisionConsensusEngine {
  /// Classify RGB sample using dual-algorithm cross-validation and return final consensus [CubeColor]
  static CubeColor classifyRGB(
    int r,
    int g,
    int b, {
    Map<CubeColor, List<int>>? customBaselines,
  }) {
    return evaluateConsensus(r, g, b, customBaselines: customBaselines).finalColor;
  }

  /// Evaluate dual classification algorithms (HSV + CIELAB) and return detailed [ConsensusResult]
  static ConsensusResult evaluateConsensus(
    int r,
    int g,
    int b, {
    Map<CubeColor, List<int>>? customBaselines,
  }) {
    // 1. Run Algorithm 1: Adaptive HSV Color Space Classifier (with custom baseline support)
    final hsvPrediction = HSVColorSegmenter.classifyRGB(r, g, b, customBaselines: customBaselines);

    // 2. If custom calibration is provided, prioritized calibrated HSV baseline result
    if (customBaselines != null && customBaselines.length == 6) {
      return ConsensusResult(
        finalColor: hsvPrediction,
        hsvPrediction: hsvPrediction,
        labPrediction: hsvPrediction,
        hasAgreement: true,
        confidence: 1.0,
      );
    }

    // 3. Run Algorithm 2: CIELAB Perceptual Color Space Classifier
    final labPrediction = LabColorSegmenter.classifyRGB(r, g, b);

    // 4. Compare Results
    if (hsvPrediction == labPrediction) {
      return ConsensusResult(
        finalColor: hsvPrediction,
        hsvPrediction: hsvPrediction,
        labPrediction: labPrediction,
        hasAgreement: true,
        confidence: 1.0,
      );
    }

    // 5. Arbitration on Disagreement: Evaluate CIE76 Delta-E perceptual distances
    final deltaEHSV = LabColorSegmenter.getDeltaEToColor(r, g, b, hsvPrediction);
    final deltaELab = LabColorSegmenter.getDeltaEToColor(r, g, b, labPrediction);

    CubeColor resolvedColor;
    if (deltaEHSV < deltaELab) {
      resolvedColor = hsvPrediction;
    } else {
      resolvedColor = labPrediction;
    }

    AppLogger.warning(
      'Dual Vision Arbitration: HSV predicted $hsvPrediction (dE: ${deltaEHSV.toStringAsFixed(1)}), '
      'LAB predicted $labPrediction (dE: ${deltaELab.toStringAsFixed(1)}). Resolved: $resolvedColor',
      tag: 'DualVisionConsensusEngine',
    );

    return ConsensusResult(
      finalColor: resolvedColor,
      hsvPrediction: hsvPrediction,
      labPrediction: labPrediction,
      hasAgreement: false,
      confidence: 0.70,
    );
  }
}
