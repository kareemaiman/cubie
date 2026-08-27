import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/vision/hsv/hsv_color_segmenter.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group("Color Calibration SQLite Persistence & Vision Tests", () {
    late DatabaseHelper dbHelper;

    setUp(() {
      dbHelper = DatabaseHelper();
    });

    test("Saving custom color profile to SQLite and retrieving as active profile", () async {
      final customBaselines = {
        CubeColor.white: [248, 248, 252],
        CubeColor.yellow: [240, 215, 10],
        CubeColor.red: [215, 30, 45],
        CubeColor.green: [20, 185, 75],
        CubeColor.orange: [245, 110, 15],
        CubeColor.blue: [10, 85, 220],
      };

      await dbHelper.saveColorProfile(
        id: "profile_speedcube_gan",
        profileName: "GAN 12 MagLev Baseline",
        baselines: customBaselines,
      );

      final active = await dbHelper.getActiveColorProfile();
      expect(active, isNotNull);
      expect(active!.length, equals(6));
      expect(active[CubeColor.yellow], equals([240, 215, 10]));
      expect(active[CubeColor.blue], equals([10, 85, 220]));
    });

    test("HSVColorSegmenter accurately classifies RGB with custom baselines", () {
      final customBaselines = {
        CubeColor.white: [240, 240, 240],
        CubeColor.yellow: [230, 200, 10],
        CubeColor.red: [200, 20, 30],
        CubeColor.green: [10, 170, 70],
        CubeColor.orange: [235, 100, 10],
        CubeColor.blue: [15, 80, 210],
      };

      // Test calibrated white
      final whiteResult = HSVColorSegmenter.classifyRGB(238, 242, 239, customBaselines: customBaselines);
      expect(whiteResult, equals(CubeColor.white));

      // Test calibrated orange vs red
      final orangeResult = HSVColorSegmenter.classifyRGB(230, 105, 15, customBaselines: customBaselines);
      expect(orangeResult, equals(CubeColor.orange));

      final redResult = HSVColorSegmenter.classifyRGB(205, 25, 28, customBaselines: customBaselines);
      expect(redResult, equals(CubeColor.red));

      // Test calibrated blue
      final blueResult = HSVColorSegmenter.classifyRGB(18, 85, 205, customBaselines: customBaselines);
      expect(blueResult, equals(CubeColor.blue));
    });
  });
}
