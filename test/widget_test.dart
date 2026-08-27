import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RubiksSolverApp());
    expect(find.byType(RubiksSolverApp), findsOneWidget);
  });
}

