import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';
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

  await AppConfig.initialize();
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
      child: MaterialApp(
        title: "Cubie",
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const FirstRunGate(),
      ),
    );
  }
}
