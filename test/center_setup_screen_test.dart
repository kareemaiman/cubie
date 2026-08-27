import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/screens/center_setup_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CenterSetupScreen Tests', () {
    testWidgets('Renders unfolded net tiles and standard preset correctly', (tester) async {
      final provider = ScannerProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CenterSetupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check title and net labels
      expect(find.text("Configure Cube Centers"), findsOneWidget);
      expect(find.text("TOP (U)"), findsOneWidget);
      expect(find.text("FRONT (F)"), findsOneWidget);
      expect(find.text("BACK (B)"), findsOneWidget);
      expect(find.text("LEFT (L)"), findsOneWidget);
      expect(find.text("RIGHT (R)"), findsOneWidget);
      expect(find.text("BOTTOM (D)"), findsOneWidget);
      expect(find.text("BOY Preset"), findsOneWidget);
      expect(find.text("SAVE & CONTINUE TO SCANNER"), findsOneWidget);
    });

    testWidgets('Selecting center positions and modifying colors updates scheme', (tester) async {
      final provider = ScannerProvider();
      bool confirmed = false;

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: MaterialApp(
            home: CenterSetupScreen(
              onConfirmed: () => confirmed = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap BOY preset button
      await tester.tap(find.text("BOY Preset"));
      await tester.pumpAndSettle();

      // Scroll to Save button and tap
      final saveBtn = find.text("SAVE & CONTINUE TO SCANNER");
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(confirmed, isTrue);
      expect(provider.upCenter, equals(CubeColor.white));
      expect(provider.downCenter, equals(CubeColor.yellow));
      expect(provider.frontCenter, equals(CubeColor.green));
      expect(provider.backCenter, equals(CubeColor.blue));
      expect(provider.rightCenter, equals(CubeColor.red));
      expect(provider.leftCenter, equals(CubeColor.orange));
    });

    testWidgets('Duplicate colors show warning banner and disable save button', (tester) async {
      final provider = ScannerProvider();

      await tester.pumpWidget(
        ChangeNotifierProvider<ScannerProvider>.value(
          value: provider,
          child: const MaterialApp(
            home: CenterSetupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap TOP (U) tile
      await tester.tap(find.text("TOP (U)"));
      await tester.pumpAndSettle();

      // Assign Yellow (which is already assigned to Bottom) to Top (U) to create a duplicate
      // Find all text widgets with "Y" and tap the palette one (last)
      final yellowTexts = find.text("Y");
      expect(yellowTexts, findsWidgets);
      await tester.tap(yellowTexts.last);
      await tester.pumpAndSettle();

      // Scroll to see warning and button if needed
      expect(find.text("Each of the 6 face centers must have a unique color."), findsOneWidget);

      // Verify the save button is disabled (onPressed is null)
      final elevatedButton = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(elevatedButton.onPressed, isNull);
    });
  });
}
