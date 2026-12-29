import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/screens/color_calibration_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper().database;
  });

  group("ColorCalibrationScreen Widget Tests", () {
    testWidgets("ColorCalibrationScreen steps through 6 colors and completes profile", (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = ScannerProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: MaterialApp(
            home: ColorCalibrationScreen(readSticker: () => [120, 110, 100]),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Step 1: WHITE
      expect(find.text("STEP 1/6"), findsOneWidget);
      expect(find.text("Target: WHITE Sticker"), findsOneWidget);

      final calibrateWhiteBtn = find.text("CALIBRATE WHITE");
      expect(calibrateWhiteBtn, findsOneWidget);
      await tester.tap(calibrateWhiteBtn);
      await tester.pumpAndSettle();

      // Step 2: YELLOW
      expect(find.text("STEP 2/6"), findsOneWidget);
      expect(find.text("Target: YELLOW Sticker"), findsOneWidget);
      await tester.tap(find.text("CALIBRATE YELLOW"));
      await tester.pumpAndSettle();

      // Step 3: RED
      expect(find.text("STEP 3/6"), findsOneWidget);
      await tester.tap(find.text("CALIBRATE RED"));
      await tester.pumpAndSettle();

      // Step 4: GREEN
      expect(find.text("STEP 4/6"), findsOneWidget);
      await tester.tap(find.text("CALIBRATE GREEN"));
      await tester.pumpAndSettle();

      // Step 5: ORANGE
      expect(find.text("STEP 5/6"), findsOneWidget);
      await tester.tap(find.text("CALIBRATE ORANGE"));
      await tester.pumpAndSettle();

      // Step 6: BLUE
      expect(find.text("STEP 6/6"), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.text("CALIBRATE BLUE"));
        await Future.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      // Completion Dialog
      expect(find.text("Calibration Complete!"), findsOneWidget);
      expect(find.text("START SCANNING"), findsOneWidget);

      // Verify ScannerProvider received calibrated baselines
      expect(provider.customBaselines, isNotNull);
      expect(provider.customBaselines!.length, equals(6));
      expect(provider.customBaselines![CubeColor.white], [120, 110, 100]);
    });
  });
}
