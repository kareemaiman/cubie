import '../../core/config/app_config.dart';
import '../../core/utils/logger.dart';
import 'app_flags.dart';

/// How fast a layer of the 3D cube turns.
enum TurnSpeed {
  fast('turn_fast_ms'),
  normal('turn_animation_ms'),
  slow('turn_slow_ms');

  final String _configKey;
  const TurnSpeed(this._configKey);

  Duration get duration => Duration(milliseconds: AppConfig.getInt(_configKey));
}

/// The chosen turn speed, kept between launches.
class TurnSpeedPreference {
  static TurnSpeed current = TurnSpeed.normal;

  static String _flag(TurnSpeed speed) => 'turn_${speed.name}';

  static Future<void> load() async {
    try {
      current = TurnSpeed.normal;
      for (final speed in [TurnSpeed.fast, TurnSpeed.slow]) {
        if (await AppFlags.isSet(_flag(speed))) current = speed;
      }
    } catch (e) {
      AppLogger.warning('Could not read the turn speed: $e', tag: 'TurnSpeedPreference');
    }
  }

  static Future<void> choose(TurnSpeed speed) async {
    current = speed;
    for (final other in TurnSpeed.values) {
      await AppFlags.clear(_flag(other));
    }
    if (speed != TurnSpeed.normal) await AppFlags.set(_flag(speed));
  }
}
