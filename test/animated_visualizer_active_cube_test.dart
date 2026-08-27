import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/domain/models/cube_algorithm.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/repositories/algorithm_repository.dart';
import 'package:rubiks_cube_solver/presentation/screens/algorithm_visualizer_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/presentation/widgets/cube_3d_view.dart';

void main() {
  group("AlgorithmVisualizerScreen Active Cube & Animation Tests", () {
    testWidgets("Switching between Target Case Setup and Active Scrambled Cube works seamlessly", (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = ScannerProvider();
      provider.updateFaceStickers(CubeColor.white, List.filled(9, CubeColor.green)); // Custom scramble face

      final alg = AlgorithmRepository.getAllAlgorithms().first; // Righty Move

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: MaterialApp(
            home: AlgorithmVisualizerScreen(algorithm: alg),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify Initial Mode is Target Case Setup
      expect(find.text("Target Case Setup"), findsOneWidget);
      expect(find.text("Active Scrambled Cube"), findsOneWidget);
      expect(find.byType(Cube3DView), findsOneWidget);

      // Tap Active Scrambled Cube mode
      await tester.tap(find.text("Active Scrambled Cube"));
      await tester.pumpAndSettle();

      // Step forward through the algorithm on the active cube
      final nextBtn = find.byIcon(Icons.skip_next_rounded);
      await tester.tap(nextBtn);
      await tester.pump(const Duration(milliseconds: 160)); // Midway animation
      await tester.pumpAndSettle(); // Finished turn

      expect(find.text("Move 1 of 4"), findsOneWidget);
      expect(find.text("Rotate Right (Red) face 90° Clockwise"), findsOneWidget);

      // Step to end
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      expect(find.text("Algorithm Complete!"), findsOneWidget);
    });
  });
}
