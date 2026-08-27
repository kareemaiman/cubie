import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/vision/hsv/hsv_color_segmenter.dart';

void main() {
  group("HSV Color Segmenter Extended Classifier Tests", () {
    test("RGB (255, 255, 255) classifies as White", () {
      expect(HSVColorSegmenter.classifyRGB(255, 255, 255), equals(CubeColor.white));
    });

    test("RGB (255, 220, 0) classifies as Yellow", () {
      expect(HSVColorSegmenter.classifyRGB(255, 220, 0), equals(CubeColor.yellow));
    });

    test("RGB (0, 200, 90) classifies as Green", () {
      expect(HSVColorSegmenter.classifyRGB(0, 200, 90), equals(CubeColor.green));
    });

    test("RGB (0, 100, 240) classifies as Blue", () {
      expect(HSVColorSegmenter.classifyRGB(0, 100, 240), equals(CubeColor.blue));
    });

    test("RGB (255, 120, 0) classifies as Orange", () {
      expect(HSVColorSegmenter.classifyRGB(255, 120, 0), equals(CubeColor.orange));
    });

    test("RGB (230, 20, 40) classifies as Red", () {
      expect(HSVColorSegmenter.classifyRGB(230, 20, 40), equals(CubeColor.red));
    });

    test("Direct HSV Value (Hue 50, Sat 0.8, Val 0.9) classifies as Yellow", () {
      const hsv = HSVColorValue(50, 0.8, 0.9);
      expect(HSVColorSegmenter.classifyHSV(hsv), equals(CubeColor.yellow));
    });

    test("Low saturation HSV Value (Sat 0.1, Val 0.9) classifies as White", () {
      const hsv = HSVColorValue(100, 0.1, 0.9);
      expect(HSVColorSegmenter.classifyHSV(hsv), equals(CubeColor.white));
    });
  });
}
