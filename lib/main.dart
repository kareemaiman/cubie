import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'app_data.dart';
import 'core/theme/app_theme.dart';
import 'core/i18n/translations.dart';
import 'core/utils/logger.dart';
import 'data/database/language_preference.dart';
import 'data/database/turn_speed_preference.dart';
import 'data/database/theme_preference.dart';
import 'presentation/widgets/first_run_gate.dart';
import 'presentation/state/scanner_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Capture Flutter UI framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.error(
      'Uncaught Flutter Framework Error: ${details.exceptionAsString()}',
      tag: 'FlutterFramework',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  // 2. Capture asynchronous Isolate & Platform errors
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    AppLogger.error(
      'Uncaught Platform/Isolate Error: $error',
      tag: 'PlatformDispatcher',
      error: error,
      stackTrace: stack,
    );
    return true;
  };

  await loadAppData(rootBundle.loadString);
  await ThemePreference.load();
  await TurnSpeedPreference.load();
  await Translations.load();
  await LanguagePreference.load();
  AppLogger.info('App initialized successfully');
  runApp(const RubiksSolverApp());
}

/// Root Application Widget
class RubiksSolverApp extends StatelessWidget {
  const RubiksSolverApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ScannerProvider()),
      ],
      child: ListenableBuilder(
        listenable: Listenable.merge([ThemePreference.mode, LanguagePreference.locale]),
        builder: (context, _) => MaterialApp(
          title: "Cubie",
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemePreference.mode.value,
          locale: LanguagePreference.locale.value,
          supportedLocales: Translations.supported,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            Translations.isArabic = Localizations.localeOf(context).languageCode == 'ar';
            return child!;
          },
          home: const FirstRunGate(),
        ),
      ),
    );
  }
}
