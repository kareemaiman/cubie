import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/screens/solution_viewer_screen.dart';
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';

void main() {
  group("SolutionViewerScreen Step 0 & Navigation Tests", () {
    testWidgets("SolutionViewerScreen renders Step 0 Initial Scrambled State by default", (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final dummyFaces = {
        CubeColor.white: List.filled(9, CubeColor.white),
        CubeColor.red: List.filled(9, CubeColor.red),
        CubeColor.green: List.filled(9, CubeColor.green),
        CubeColor.yellow: List.filled(9, CubeColor.yellow),
        CubeColor.orange: List.filled(9, CubeColor.orange),
        CubeColor.blue: List.filled(9, CubeColor.blue),
      };

      final dummySolution = SolutionResult.success(["R", "U", "R'", "U'"]);

      await tester.pumpWidget(
        MaterialApp(
          home: SolutionViewerScreen(
            solution: dummySolution,
            scannedFaces: dummyFaces,
            stdScannedFaces: dummyFaces,
            colorMap: {for (var c in CubeColor.values) c: c},
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check for Step 0 initial state text
      expect(find.textContaining("Step 0 of 4"), findsOneWidget);
      expect(find.text("START"), findsOneWidget);
      expect(find.text("Initial Scrambled State — Ready for Move 1"), findsOneWidget);

      // Step forward to Move 1 (R)
      final nextBtn = find.byIcon(Icons.skip_next);
      expect(nextBtn, findsOneWidget);
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining("Step 1 of 4"), findsOneWidget);
      expect(find.text("R"), findsOneWidget);

      // Step back to Step 0
      final prevBtn = find.byIcon(Icons.skip_previous);
      await tester.tap(prevBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining("Step 0 of 4"), findsOneWidget);
      expect(find.text("START"), findsOneWidget);
    });
  });
}
