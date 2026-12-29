import 'package:flutter/material.dart';
import '../../core/utils/logger.dart';
import 'app_flags.dart';

/// The chosen language; null follows the phone. Listen to it to rebuild.
class LanguagePreference {
  static final ValueNotifier<Locale?> locale = ValueNotifier(null);
  static const _codes = ['en', 'ar'];

  static Future<void> load() async {
    try {
      for (final code in _codes) {
        if (await AppFlags.isSet('lang_$code')) locale.value = Locale(code);
      }
    } catch (e) {
      AppLogger.warning('Could not read the language choice: $e', tag: 'LanguagePreference');
    }
  }

  static Future<void> choose(Locale? choice) async {
    locale.value = choice;
    for (final code in _codes) {
      await AppFlags.clear('lang_$code');
    }
    if (choice != null) await AppFlags.set('lang_${choice.languageCode}');
  }
}
