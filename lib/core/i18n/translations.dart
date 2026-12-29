import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/logger.dart';

/// The app's texts are written in English in the code and looked up here.
/// A text without a translation is shown in English.
class Translations {
  static const supported = [Locale('en'), Locale('ar')];

  static Map<String, String> _arabic = {};

  /// Set by the app from the locale it is showing.
  static bool isArabic = false;

  static Future<void> load() async {
    try {
      final json = await rootBundle.loadString('assets/i18n/ar.json');
      _arabic = Map<String, String>.from(jsonDecode(json) as Map);
    } catch (e) {
      AppLogger.warning('Could not load the Arabic texts: $e', tag: 'Translations');
    }
  }

  /// Letter spacing pulls joined Arabic letters apart, so it is dropped there.
  static double spacing(double value) => isArabic ? 0 : value;
}

/// [english] in the current language. `{name}` parts are filled from [values].
String tr(String english, [Map<String, Object> values = const {}]) {
  var text = Translations.isArabic ? Translations._arabic[english] ?? english : english;
  values.forEach((name, value) => text = text.replaceAll('{$name}', '$value'));
  return text;
}

/// Keeps [child] left to right. For cube layouts, move sequences and playback
/// buttons, which must not be mirrored in right-to-left languages.
Widget ltr(Widget child) => Directionality(textDirection: TextDirection.ltr, child: child);
