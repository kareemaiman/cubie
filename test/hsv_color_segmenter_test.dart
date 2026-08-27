import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/vision/hsv/hsv_color_segmenter.dart';

void main() {
  group("HSV Color Segmenter Tests", () {
    test("RGB (255, 255, 255) classifies as White", () {
      final color = HSVColorSegmenter.classifyRGB(255, 255, 255);
      expect(color, equals(CubeColor.white));
    });

    test("RGB (255, 215, 0) classifies as Yellow", () {
      final color = HSVColorSegmenter.classifyRGB(255, 215, 0);
      expect(color, equals(CubeColor.yellow));
    });

    test("RGB (0, 230, 118) classifies as Green", () {
      final color = HSVColorSegmenter.classifyRGB(0, 230, 118);
      expect(color, equals(CubeColor.green));
    });

    test("RGB (41, 121, 255) classifies as Blue", () {
      final color = HSVColorSegmenter.classifyRGB(41, 121, 255);
      expect(color, equals(CubeColor.blue));
    });

    test("RGB (255, 145, 0) classifies as Orange", () {
      final color = HSVColorSegmenter.classifyRGB(255, 145, 0);
      expect(color, equals(CubeColor.orange));
    });

    test("RGB (255, 23, 68) classifies as Red", () {
      final color = HSVColorSegmenter.classifyRGB(255, 23, 68);
      expect(color, equals(CubeColor.red));
    });

    test("High-Contrast Discrimination: Red vs Orange with low green channel", () {
      expect(HSVColorSegmenter.classifyRGB(210, 30, 20), equals(CubeColor.red));
      expect(HSVColorSegmenter.classifyRGB(230, 90, 10), equals(CubeColor.orange));
    });

    test("High-Contrast Discrimination: Blue vs White under cool lighting", () {
      expect(HSVColorSegmenter.classifyRGB(180, 185, 195), equals(CubeColor.white));
      expect(HSVColorSegmenter.classifyRGB(20, 80, 210), equals(CubeColor.blue));
    });
  });
}
