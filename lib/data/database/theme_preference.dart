import 'package:flutter/material.dart';
import '../../core/utils/logger.dart';
import 'app_flags.dart';

/// The chosen theme: follow the phone, light or dark. Listen to it to rebuild.
class ThemePreference {
  static final ValueNotifier<ThemeMode> mode = ValueNotifier(ThemeMode.system);

  static String _flag(ThemeMode mode) => 'theme_${mode.name}';

  static Future<void> load() async {
    try {
      for (final choice in [ThemeMode.light, ThemeMode.dark]) {
        if (await AppFlags.isSet(_flag(choice))) mode.value = choice;
      }
    } catch (e) {
      AppLogger.warning('Could not read the theme choice: $e', tag: 'ThemePreference');
    }
  }

  static Future<void> choose(ThemeMode choice) async {
    mode.value = choice;
    for (final other in [ThemeMode.light, ThemeMode.dark]) {
      if (other != choice) await AppFlags.clear(_flag(other));
    }
    if (choice != ThemeMode.system) await AppFlags.set(_flag(choice));
  }
}
