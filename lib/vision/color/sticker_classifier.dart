import '../../domain/models/cube_color.dart';
import '../consensus/dual_vision_consensus_engine.dart';

/// Classifies camera readings independently of how bright the scene is
class StickerClassifier {
  static const int _targetPeak = 235;

  /// Below this the pixel is mostly sensor noise, so it is left unscaled
  static const int _noiseFloor = 25;

  /// Scales an RGB reading so its strongest channel has a fixed brightness
  static List<int> normalize(List<int> rgb) {
    final peak = rgb.reduce((a, b) => a > b ? a : b);
    if (peak < _noiseFloor) return rgb;
    return [for (final v in rgb) (v * _targetPeak / peak).round()];
  }

  /// Color of one RGB reading, using the calibrated [baselines] when present
  static CubeColor classify(
    List<int> rgb, {
    Map<CubeColor, List<int>>? baselines,
  }) {
    final n = normalize(rgb);
    return DualVisionConsensusEngine.classifyRGB(
      n[0],
      n[1],
      n[2],
      customBaselines: baselines?.map((color, v) => MapEntry(color, normalize(v))),
    );
  }
}
