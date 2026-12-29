import 'core/config/app_config.dart';
import 'core/utils/logger.dart';
import 'data/database/seed_data.dart';
import 'domain/repositories/algorithm_repository.dart';
import 'presentation/screens/onboarding_slide_data.dart';

/// The data files the app is built from, and who reads each one.
final Map<String, void Function(String)> _dataFiles = {
  'assets/config/app_config.json': AppConfig.loadJson,
  'assets/data/algorithms.json': AlgorithmRepository.loadJson,
  'assets/data/guide.json': OnboardingSlideRepository.loadJson,
  'assets/data/presets.json': SeedData.loadJson,
};

/// Loads every data file. A broken one is logged and the rest still load.
Future<void> loadAppData(Future<String> Function(String path) read) async {
  for (final file in _dataFiles.entries) {
    try {
      file.value(await read(file.key));
    } catch (e, stack) {
      AppLogger.error('Could not load ${file.key}: $e', tag: 'AppData', error: e, stackTrace: stack);
    }
  }
}
