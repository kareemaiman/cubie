import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/domain/models/cube_algorithm.dart';
import 'package:rubiks_cube_solver/domain/repositories/algorithm_repository.dart';
import 'package:rubiks_cube_solver/presentation/screens/algorithm_library_screen.dart';
import 'package:rubiks_cube_solver/presentation/screens/algorithm_visualizer_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/presentation/widgets/algorithm_card_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Algorithm Library & Visualizer Integration Tests', () {
    testWidgets('AlgorithmLibraryScreen renders 4 tabs and loads algorithms', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AlgorithmLibraryScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Check Tabs specifically using widgetWithText
      expect(find.widgetWithText(Tab, "BEGINNER"), findsOneWidget);
      expect(find.widgetWithText(Tab, "INTERMEDIATE"), findsOneWidget);
      expect(find.widgetWithText(Tab, "ADVANCED"), findsOneWidget);
      expect(find.widgetWithText(Tab, "ROADMAP"), findsOneWidget);

      // Verify Beginner list loaded
      expect(find.widgetWithText(AlgorithmCardWidget, "Righty Move (Sexy Move)"), findsOneWidget);

      // Switch to Intermediate Tab
      await tester.tap(find.widgetWithText(Tab, "INTERMEDIATE"));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AlgorithmCardWidget, "F2L: Basic Right Insert"), findsOneWidget);

      // Switch to Advanced Tab
      await tester.tap(find.widgetWithText(Tab, "ADVANCED"));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AlgorithmCardWidget, "Sledgehammer Trigger"), findsOneWidget);

      // Switch to Roadmap Tab
      await tester.tap(find.widgetWithText(Tab, "ROADMAP"));
      await tester.pumpAndSettle();
      expect(find.text("Rubik's Cube Learning Roadmap"), findsOneWidget);
      expect(find.text("Beginner: Layer-by-Layer (LBL)"), findsOneWidget);
      expect(find.text("Intermediate: 2-Look CFOP"), findsOneWidget);
      expect(find.text("Advanced: Full CFOP & Speedcubing"), findsOneWidget);
    });

    testWidgets('Searching algorithms filters list dynamically', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AlgorithmLibraryScreen(),
        ),
      );
      await tester.pumpAndSettle();

      // Enter search query
      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);
      await tester.enterText(searchField, "Lefty Move");
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AlgorithmCardWidget, "Lefty Move"), findsOneWidget);
      expect(find.widgetWithText(AlgorithmCardWidget, "Righty Move (Sexy Move)"), findsNothing);

      // Clear search
      final clearBtn = find.byIcon(Icons.clear);
      expect(clearBtn, findsOneWidget);
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AlgorithmCardWidget, "Righty Move (Sexy Move)"), findsOneWidget);
    });

    testWidgets('Launching AlgorithmVisualizerScreen allows full playback and stepping', (tester) async {
      final alg = AlgorithmRepository.getAllAlgorithms().first; // Righty Move

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>(
          create: (_) => ScannerProvider(),
          child: MaterialApp(
            home: AlgorithmVisualizerScreen(algorithm: alg),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check title and initial state
      expect(find.text(alg.name), findsOneWidget);
      expect(find.text("SETUP"), findsOneWidget);
      expect(find.text("Drag in 3D to rotate perspective"), findsOneWidget);

      // Step next (use ensureVisible)
      final nextBtn = find.byIcon(Icons.skip_next_rounded);
      await tester.ensureVisible(nextBtn);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      expect(find.text("Move 1 of 4"), findsOneWidget);

      // Step next 3 more times to finish
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      expect(find.text("Algorithm Complete!"), findsOneWidget);
      expect(find.text("Case resolved successfully"), findsOneWidget);

      // Step back
      final prevBtn = find.byIcon(Icons.skip_previous_rounded);
      await tester.ensureVisible(prevBtn);
      await tester.pumpAndSettle();
      await tester.tap(prevBtn);
      await tester.pumpAndSettle();
      expect(find.text("Move 3 of 4"), findsOneWidget);

      // Reset
      final resetBtn = find.byIcon(Icons.refresh_rounded);
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();
      expect(find.text("Initial State (Pre-Algorithm)"), findsOneWidget);

      // Toggle Loop
      final loopBtn = find.byIcon(Icons.repeat_rounded);
      await tester.tap(loopBtn);
      await tester.pump();
      expect(find.byIcon(Icons.repeat_one_rounded), findsOneWidget);
    });
  });
}
