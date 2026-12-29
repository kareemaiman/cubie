import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/core/i18n/translations.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/data/database/language_preference.dart';
import 'package:rubiks_cube_solver/domain/repositories/algorithm_repository.dart';
import 'package:rubiks_cube_solver/presentation/screens/onboarding_slide_data.dart';
import 'package:rubiks_cube_solver/presentation/screens/timer_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _arabic = Map<String, String>.from(jsonDecode(File('assets/i18n/ar.json').readAsStringSync()) as Map);

Set<String> _placeholders(String text) => {for (final m in RegExp(r'\{\w+\}').allMatches(text)) m[0]!};

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper().database;
  });

  test('every text written in tr() has an Arabic translation', () {
    final call = RegExp(r'''\btr\(\s*('(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*")''');
    final missing = <String>{};
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.dart')) continue;
      for (final match in call.allMatches(file.readAsStringSync())) {
        final literal = match[1]!;
        final text = literal.substring(1, literal.length - 1).replaceAll(r"\'", "'").replaceAll(r'\"', '"');
        if (!_arabic.containsKey(text)) missing.add(text);
      }
    }
    expect(missing, isEmpty);
  });

  test('algorithms and the guide are translated', () {
    final texts = <String>[
      for (final a in AlgorithmRepository.getAllAlgorithms()) ...[
        a.name,
        a.category,
        a.description,
        a.recognitionPattern,
        a.fingerTricksTips,
      ],
      for (final s in OnboardingSlideRepository.getSlides()) ...[
        s.category,
        s.title,
        s.subtitle,
        ...s.bulletPoints,
        if (s.proTip != null) s.proTip!,
      ],
    ];
    expect([for (final t in texts) if (!_arabic.containsKey(t)) t], isEmpty);
  });

  test('translations keep every {value} of the English text', () {
    for (final e in _arabic.entries) {
      expect(_placeholders(e.value), _placeholders(e.key), reason: e.key);
    }
  });

  test('the chosen language is remembered', () async {
    for (final choice in [const Locale('ar'), const Locale('en'), null]) {
      await LanguagePreference.choose(choice);
      LanguagePreference.locale.value = null;
      await LanguagePreference.load();
      expect(LanguagePreference.locale.value, choice);
    }
  });

  testWidgets('Arabic is shown right to left, the clock left to right', (tester) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(Translations.load);
    addTearDown(() => Translations.isArabic = false);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: Translations.supported,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        Translations.isArabic = Localizations.localeOf(context).languageCode == 'ar';
        return child!;
      },
      home: const TimerScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('المؤقت'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('المؤقت'))), TextDirection.rtl);
    expect(tester.widget<Text>(find.byKey(const Key('time'))).textDirection, TextDirection.ltr);
  });
}
