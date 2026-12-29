import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/core/theme/app_theme.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/data/database/theme_preference.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Contrast ratio between two colors, as defined by the web accessibility rules.
double _contrast(Color text, Color background) {
  final a = Color.alphaBlend(text, background).computeLuminance() + 0.05;
  final b = background.computeLuminance() + 0.05;
  return a > b ? a / b : b / a;
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper().database;
  });

  test('text stays readable in both themes', () {
    for (final brightness in Brightness.values) {
      final p = AppPalette.of(brightness);
      for (final background in [p.background, p.surface]) {
        expect(_contrast(p.ink, background), greaterThan(12), reason: '$brightness text');
        expect(_contrast(p.accent, background), greaterThan(4.5), reason: '$brightness accent');
        expect(_contrast(p.success, background), greaterThan(4.5), reason: '$brightness success');
      }
      expect(_contrast(p.onAccent, p.accent), greaterThan(4.5), reason: '$brightness button');
    }
  });

  test('the chosen theme is remembered', () async {
    for (final choice in [ThemeMode.light, ThemeMode.dark, ThemeMode.system]) {
      await ThemePreference.choose(choice);
      ThemePreference.mode.value = ThemeMode.system;
      await ThemePreference.load();
      expect(ThemePreference.mode.value, choice);
    }
  });
}
