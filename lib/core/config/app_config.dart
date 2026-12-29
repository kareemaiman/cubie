import 'dart:convert';

/// Centralized Configuration Manager
/// Loads and exposes application-wide constants, vision thresholds, and solver settings.
class AppConfig {
  static Map<String, dynamic> _config = {};

  /// Default fallback configuration
  static final Map<String, dynamic> _defaults = {
    "app_name": "Cubie",
    "version": "1.3.0",
    "max_solver_moves": 30,
    "max_pathfinding_steps": 40000,
    "solver_timeout_ms": 2000,
    "vision_fps_cap": 15,
    "default_lighting_preset": "standard_room",
    "camera_resolution": "medium",
    "scramble_length": 20,
    "timer_inspection_seconds": 15,
    "timer_hold_ms": 300,
    "turn_animation_ms": 320,
    "turn_fast_ms": 180,
    "turn_slow_ms": 600,
    "lesson_step_ms": 900
  };

  /// The fallback values, so a test can compare them with the file.
  static Map<String, dynamic> get defaults => Map.unmodifiable(_defaults);

  /// Takes the settings from [text] (assets/config/app_config.json).
  static void loadJson(String text) {
    _config = json.decode(text) as Map<String, dynamic>;
  }

  /// Read dynamic string value
  static String getString(String key) => _config[key]?.toString() ?? _defaults[key]?.toString() ?? '';

  /// Read dynamic int value
  static int getInt(String key) => int.tryParse(_config[key]?.toString() ?? '') ?? (_defaults[key] as int? ?? 0);

  /// Read dynamic double value
  static double getDouble(String key) => double.tryParse(_config[key]?.toString() ?? '') ?? (_defaults[key] as double? ?? 0.0);

  /// Read dynamic bool value
  static bool getBool(String key) => _config[key] == true || _config[key] == 'true';
}
