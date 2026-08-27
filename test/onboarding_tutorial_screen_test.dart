import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/presentation/screens/onboarding_slide_data.dart';
import 'package:rubiks_cube_solver/presentation/screens/onboarding_tutorial_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/presentation/screens/camera_scanner_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class MockCameraPlatform extends Mock with MockPlatformInterfaceMixin implements CameraPlatform {}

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
    when(() => mockPlatform.availableCameras()).thenAnswer((_) async => []);
  });

  group('Onboarding Tutorial Screen & Workflow Tests', () {
    test('OnboardingSlideRepository returns 6 complete slides', () {
      final slides = OnboardingSlideRepository.getSlides();
      expect(slides.length, equals(6));
      expect(slides[0].category, equals("GETTING STARTED"));
      expect(slides[1].category, equals("STEP 1: CENTERS SETUP"));
      expect(slides[2].category, equals("STEP 2: CAMERA SCAN"));
      expect(slides[3].category, equals("STEP 3: MANUAL EDITING"));
      expect(slides[4].category, equals("STEP 4: 3D SOLUTION"));
      expect(slides[5].category, equals("YOU'RE READY!"));
    });

    testWidgets('OnboardingTutorialScreen renders initial slide and elements correctly', (tester) async {
      bool completed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: OnboardingTutorialScreen(
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Header
      expect(find.text("Guide 1 of 6"), findsOneWidget);
      expect(find.text("SKIP"), findsOneWidget);

      // Verify Slide 1 Content
      expect(find.text("Welcome to Cubie"), findsOneWidget);
      expect(find.text("GETTING STARTED"), findsOneWidget);
      expect(find.text("NEXT STEP"), findsOneWidget);

      // Verify Skip button fires onComplete
      await tester.tap(find.text("SKIP"));
      await tester.pumpAndSettle();
      expect(completed, isTrue);
    });

    testWidgets('Stepping forward through slides transitions smoothly to START SOLVING', (tester) async {
      bool completed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: OnboardingTutorialScreen(
            onComplete: () => completed = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Slide 1 -> 2
      expect(find.text("Welcome to Cubie"), findsOneWidget);
      await tester.tap(find.text("NEXT STEP"));
      await tester.pumpAndSettle();

      // Slide 2 -> 3
      expect(find.text("Upfront Center Configuration"), findsOneWidget);
      expect(find.text("Guide 2 of 6"), findsOneWidget);
      await tester.tap(find.text("NEXT STEP"));
      await tester.pumpAndSettle();

      // Slide 3 -> 4
      expect(find.text("Scanning Your Cube"), findsOneWidget);
      await tester.tap(find.text("NEXT STEP"));
      await tester.pumpAndSettle();

      // Slide 4 -> 5
      expect(find.text("Manual Color Overrides"), findsOneWidget);
      await tester.tap(find.text("NEXT STEP"));
      await tester.pumpAndSettle();

      // Slide 5 -> 6
      expect(find.text("Interactive 3D Move Player"), findsOneWidget);
      await tester.tap(find.text("NEXT STEP"));
      await tester.pumpAndSettle();

      // Slide 6 (Final)
      expect(find.text("Ready to Solve"), findsOneWidget);
      expect(find.text("Guide 6 of 6"), findsOneWidget);
      expect(find.text("START SOLVING"), findsOneWidget);

      // Test Back button
      expect(find.text("Back"), findsOneWidget);
      await tester.tap(find.text("Back"));
      await tester.pumpAndSettle();
      expect(find.text("Interactive 3D Move Player"), findsOneWidget);

      // Advance back to slide 6 and tap START SOLVING
      await tester.tap(find.text("NEXT STEP"));
      await tester.pumpAndSettle();
      expect(find.text("START SOLVING"), findsOneWidget);

      await tester.tap(find.text("START SOLVING"));
      await tester.pumpAndSettle();
      expect(completed, isTrue);
    });

    testWidgets('Opening User Guide & Tutorial from AppDrawer presents OnboardingTutorialScreen', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ScannerProvider()),
          ],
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

      // Tap User Guide & Tutorial in Drawer
      final helpTile = find.text("User Guide & Tutorial");
      expect(helpTile, findsOneWidget);

      await tester.tap(helpTile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Verify Onboarding Screen is presented
      expect(find.byType(OnboardingTutorialScreen), findsOneWidget);
      expect(find.text("Welcome to Cubie"), findsOneWidget);

      // Close / Skip tutorial
      await tester.runAsync(() async {
        await tester.tap(find.text("SKIP"));
        await Future.delayed(const Duration(milliseconds: 100));
      });
      await tester.pumpAndSettle();

      // Returned back to CameraScannerScreen
      expect(find.byType(CameraScannerScreen), findsOneWidget);
    });
  });
}
