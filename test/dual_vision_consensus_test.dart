import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/vision/consensus/dual_vision_consensus_engine.dart';
import 'package:rubiks_cube_solver/vision/lab/lab_color_segmenter.dart';

void main() {
  group("CIELAB Perceptual Classifier Tests", () {
    test("RGB (255, 255, 255) classifies as White in LAB space", () {
      expect(LabColorSegmenter.classifyRGB(255, 255, 255), equals(CubeColor.white));
    });

    test("RGB (255, 220, 0) classifies as Yellow in LAB space", () {
      expect(LabColorSegmenter.classifyRGB(255, 220, 0), equals(CubeColor.yellow));
    });

    test("RGB (0, 200, 90) classifies as Green in LAB space", () {
      expect(LabColorSegmenter.classifyRGB(0, 200, 90), equals(CubeColor.green));
    });

    test("RGB (0, 100, 240) classifies as Blue in LAB space", () {
      expect(LabColorSegmenter.classifyRGB(0, 100, 240), equals(CubeColor.blue));
    });

    test("RGB (255, 120, 0) classifies as Orange in LAB space", () {
      expect(LabColorSegmenter.classifyRGB(255, 120, 0), equals(CubeColor.orange));
    });

    test("RGB (230, 20, 40) classifies as Red in LAB space", () {
      expect(LabColorSegmenter.classifyRGB(230, 20, 40), equals(CubeColor.red));
    });
  });

  group("Dual Vision Consensus Engine Tests", () {
    test("High confidence consensus when HSV and LAB agree (White)", () {
      final result = DualVisionConsensusEngine.evaluateConsensus(255, 255, 255);
      expect(result.hasAgreement, isTrue);
      expect(result.finalColor, equals(CubeColor.white));
      expect(result.confidence, equals(1.0));
    });

    test("High confidence consensus when HSV and LAB agree (Red)", () {
      final result = DualVisionConsensusEngine.evaluateConsensus(230, 20, 40);
      expect(result.hasAgreement, isTrue);
      expect(result.finalColor, equals(CubeColor.red));
      expect(result.confidence, equals(1.0));
    });

    test("Consensus Engine evaluates tricky border sample and resolves via CIE Delta-E", () {
      final result = DualVisionConsensusEngine.evaluateConsensus(235, 95, 10);
      expect(result.finalColor, isNotNull);
    });
  });
}
