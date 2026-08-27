import 'dart:async';
import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:provider/provider.dart';

import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/screens/camera_scanner_screen.dart';
import 'package:rubiks_cube_solver/presentation/screens/center_setup_screen.dart';
import 'package:rubiks_cube_solver/presentation/screens/manual_input_screen.dart';
import 'package:rubiks_cube_solver/presentation/screens/solution_viewer_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/presentation/widgets/manual_color_picker_dialog.dart';
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Mock CameraPlatform using mocktail
class MockCameraPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements CameraPlatform {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper().database;
  });

  late MockCameraPlatform mockPlatform;

  setUp(() {
    mockPlatform = MockCameraPlatform();
    CameraPlatform.instance = mockPlatform;
  });

  group('Camera Scanner Screen & Manual Override Integration Tests', () {
    testWidgets('Camera initialization failure shows error banner', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenThrow(Exception('Simulated camera hardware error'));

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

      // Verify that the camera access error banner is displayed
      expect(find.textContaining('Camera access error: Exception: Simulated camera hardware error'), findsOneWidget);

      // Verify app bar action buttons are still present and accessible
      expect(find.byIcon(Icons.edit), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('No camera hardware detected shows appropriate error banner', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenAnswer((_) async => <CameraDescription>[]);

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

      expect(find.text('No camera hardware detected.'), findsOneWidget);
    });

    testWidgets('Manual Color Picker Dialog allows editing face stickers and saving', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenAnswer((_) async => <CameraDescription>[]);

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

      // Tap the edit icon in the app bar actions
      final editButton = find.byIcon(Icons.edit);
      expect(editButton, findsOneWidget);
      await tester.tap(editButton);
      await tester.pumpAndSettle();

      // Verify dialog is open
      expect(find.byType(ManualColorPickerDialog), findsOneWidget);

      // Tap the first sticker cell in the 3x3 grid (represented by text 'U' since U is White)
      final firstCell = find.descendant(
        of: find.byType(GridView),
        matching: find.text('U'),
      ).first;
      await tester.tap(firstCell);
      await tester.pump();

      // Select Yellow ('D') from the palette wrap buttons at the bottom of the dialog
      final yellowPalette = find.descendant(
        of: find.byType(Wrap),
        matching: find.text('D'),
      );
      await tester.tap(yellowPalette);
      await tester.pump();

      // Tap SAVE FACE to apply edits
      final saveButton = find.text('SAVE FACE');
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Verify dialog is closed and capture button text has updated to NEXT FACE
      expect(find.byType(ManualColorPickerDialog), findsNothing);
      expect(find.text('NEXT FACE'), findsOneWidget);
    });

    testWidgets('NEXT FACE button advances step index without overwriting manual overrides', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenAnswer((_) async => <CameraDescription>[]);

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

      // Edit WHITE face stickers and save
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE FACE'));
      await tester.pumpAndSettle();

      // Confirm we are at step 1 (WHITE)
      expect(find.textContaining('WHITE FACE'), findsOneWidget);
      expect(find.text('NEXT FACE'), findsOneWidget);

      // Tap next face
      await tester.tap(find.text('NEXT FACE'));
      await tester.pumpAndSettle();

      // Verify we successfully advanced to step 2 (RED)
      expect(find.textContaining('RED FACE'), findsOneWidget);
      expect(provider.scannedFaces[CubeColor.white], isNotNull);
    });

    testWidgets('Center configuration via AppDrawer navigates to CenterSetupScreen and updates scheme', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenAnswer((_) async => <CameraDescription>[]);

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

      // Open AppDrawer
      final scaffoldFinder = find.byType(Scaffold);
      tester.state<ScaffoldState>(scaffoldFinder).openDrawer();
      await tester.pumpAndSettle();

      // Tap Configure Cube Centers in AppDrawer
      await tester.tap(find.text('Configure Cube Centers'));
      await tester.pumpAndSettle();

      // Verify CenterSetupScreen is displayed
      expect(find.byType(CenterSetupScreen), findsOneWidget);

      // Tap BOY Preset
      await tester.tap(find.text('BOY Preset'));
      await tester.pumpAndSettle();

      // Save and return
      final saveBtn = find.text('SAVE & CONTINUE TO SCANNER');
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(saveBtn);
        await Future.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      // Verify scheme is set
      expect(provider.upCenter, equals(CubeColor.white));
      expect(provider.downCenter, equals(CubeColor.yellow));
      expect(provider.frontCenter, equals(CubeColor.green));
    });

    testWidgets('Bottom bar MANUAL INPUT button navigates to ManualInputScreen', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenAnswer((_) async => <CameraDescription>[]);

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

      // Tap the MANUAL INPUT button in bottom bar
      await tester.tap(find.text('MANUAL INPUT'));
      await tester.pumpAndSettle();

      // Verify we navigated to manual input grid editor page
      expect(find.byType(ManualInputScreen), findsOneWidget);
    });

    testWidgets('Refresh icon resets scan progress', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenAnswer((_) async => <CameraDescription>[]);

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

      // Capture first face
      await tester.tap(find.text('CAPTURE FACE'));
      await tester.pumpAndSettle();
      expect(provider.currentStepIndex, equals(1));

      // Tap reset refresh icon
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      // Confirm index and progress reset to start
      expect(provider.currentStepIndex, equals(0));
      expect(provider.scannedFaces.isEmpty, isTrue);
    });

    testWidgets('E2E scanning sequence navigates to SolutionViewerScreen when solved', (WidgetTester tester) async {
      when(() => mockPlatform.availableCameras()).thenAnswer((_) async => <CameraDescription>[]);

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

      // Simulate capturing all 6 faces matching standard color configurations (Solved state)
      // Steps 1 to 5: Capture Face
      for (int i = 0; i < 5; i++) {
        await tester.tap(find.text('CAPTURE FACE'));
        await tester.pumpAndSettle();
      }

      // Step 6: Complete & Solve
      await tester.tap(find.text('COMPLETE & SOLVE'));
      await tester.pump(); // Starts the solver future

      // Yield control to the real host event loop to process background Isolate port communication
      await tester.runAsync(() async {
        int timeoutTicks = 0;
        while (provider.isSolving && timeoutTicks < 100) {
          await Future.delayed(const Duration(milliseconds: 20));
          timeoutTicks++;
        }
      });

      // Pump to rebuild and process navigation
      await tester.pump();
      await tester.pumpAndSettle();

      // Verify SolutionViewerScreen is successfully pushed and displayed
      expect(find.byType(SolutionViewerScreen), findsOneWidget);
      expect(find.textContaining('Rotate the indicated face color'), findsOneWidget);
    });

    testWidgets('Manual input solver failure does NOT navigate to SolutionViewerScreen and displays error banner', (WidgetTester tester) async {
      final provider = ScannerProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: ManualInputScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Simulate a failed solve result (e.g. step budget exceeded)
      provider.solutionResultForTesting = SolutionResult.failure('Pathfinding search exceeded step budget');
      provider.notifyListenersForTesting();

      await tester.pumpAndSettle();

      // Ensure SolutionViewerScreen was NOT pushed
      expect(find.byType(SolutionViewerScreen), findsNothing);
      // Ensure the error banner is rendered on screen
      expect(find.text('Pathfinding search exceeded step budget'), findsOneWidget);
    });
  });
}
