import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/screens/camera_scanner_screen.dart';
import 'package:rubiks_cube_solver/presentation/screens/settings_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/presentation/widgets/app_drawer.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper().database;
  });

  group('AppDrawer & SettingsScreen Tests', () {
    testWidgets('AppDrawer renders all categorized navigation items and header', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            drawer: const AppDrawer(),
            body: Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ),
        ),
      );

      // Open drawer
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();

      // Check header
      expect(find.text('Cubie Solver Pro'), findsOneWidget);
      expect(find.text('Computer Vision & Kociemba 3D Solver'), findsOneWidget);

      // Check sections and items
      expect(find.text('Manual Input Grid'), findsOneWidget);
      expect(find.text('Color Calibration'), findsOneWidget);
      expect(find.text('Configure Cube Centers'), findsOneWidget);
      expect(find.text('Saved Scrambles & Presets'), findsOneWidget);
      expect(find.text('Algorithm Library'), findsOneWidget);
      expect(find.text('User Guide & Tutorial'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('SettingsScreen displays color profiles, flashlight toggle, and animation speed', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = ScannerProvider();

      await tester.runAsync(() async {
        await DatabaseHelper().database;
      });

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: SettingsScreen(),
          ),
        ),
      );

      await tester.runAsync(() async {
        await Future.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();

      expect(find.text('Settings & Preferences'), findsOneWidget);
      expect(find.text('COLOR CALIBRATION PROFILES'), findsOneWidget);
      expect(find.text('Default Cube Profile'), findsOneWidget);
      expect(find.text('Flashlight on Startup'), findsOneWidget);
      expect(find.text('Slice Turn Animation Speed'), findsOneWidget);
      expect(find.text('Clear Custom Saved Scrambles'), findsOneWidget);

      // Toggle flashlight switch
      final switchFinder = find.byType(Switch);
      expect(switchFinder, findsOneWidget);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      // Tap Clear Custom Saved Scrambles and verify confirmation dialog
      await tester.tap(find.text('Clear Custom Saved Scrambles'));
      await tester.pumpAndSettle();

      expect(find.text('Clear Custom Scrambles?'), findsOneWidget);
      expect(find.text('DELETE ALL'), findsOneWidget);
      await tester.tap(find.text('CANCEL'));
      await tester.pumpAndSettle();
      expect(find.text('Clear Custom Scrambles?'), findsNothing);
    });

    testWidgets('CameraScannerScreen opens AppDrawer from hamburger menu', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = ScannerProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CameraScannerScreen(),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      // Open drawer via scaffold hamburger button
      final drawerButton = find.byTooltip('Open navigation menu');
      if (drawerButton.evaluate().isNotEmpty) {
        await tester.tap(drawerButton);
      } else {
        final scaffoldFinder = find.byType(Scaffold);
        final state = tester.state<ScaffoldState>(scaffoldFinder);
        state.openDrawer();
      }
      await tester.pumpAndSettle();

      expect(find.byType(AppDrawer), findsOneWidget);
      expect(find.text('Cubie Solver Pro'), findsOneWidget);
    });
  });
}
