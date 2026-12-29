import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/presentation/screens/learn_solve_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';

void main() {
  testWidgets('the lesson starts at stage 1 and steps through turns', (tester) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => ScannerProvider(),
      child: const MaterialApp(home: LearnSolveScreen()),
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('Stage 1 of 7'), findsOneWidget);
    expect(find.textContaining('YELLOW on top and GREEN facing you'), findsOneWidget);
    expect(find.textContaining('practice cube'), findsOneWidget);

    await tester.tap(find.byTooltip('Next turn'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^1 / \d+$')), findsOneWidget);

    await tester.tap(find.text('Next stage'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Stage 2 of 7'), findsOneWidget);

    await tester.tap(find.byTooltip('Back one turn'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Stage 1 of 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
