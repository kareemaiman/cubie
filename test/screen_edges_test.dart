import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/presentation/screens/settings_screen.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('settings end above the navigation buttons', (tester) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await tester.runAsync(() => DatabaseHelper().database);
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding(bottom: 96); // 48 logical pixels
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => ScannerProvider(),
      child: const MaterialApp(home: SettingsScreen()),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();

    expect(tester.getRect(find.byType(ListView)).bottom, lessThanOrEqualTo(700 - 48));
  });

  test('the name given to a calibrated profile has a translation', () {
    final arabic = jsonDecode(File('assets/i18n/ar.json').readAsStringSync()) as Map;
    expect(arabic, contains('Calibrated Physical Cube'));
  });
}
