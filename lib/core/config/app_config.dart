import 'dart:convert';
import 'package:flutter/services.dart';

/// Centralized Configuration Manager
/// Loads and exposes application-wide constants, vision thresholds, and solver settings.
class AppConfig {
  static Map<String, dynamic> _config = {};

  /// Default fallback configuration
  static final Map<String, dynamic> _defaults = {
    "app_name": "Cubie",
    "version": "0.1.0",
    "max_solver_moves": 30,
    "max_pathfinding_steps": 300000,
    "solver_timeout_ms": 2000,
    "vision_fps_cap": 15,
    "contrast_multiplier": 1.35,
    "grid_norm_start": 0.25,
    "grid_norm_size": 0.50,
    "default_lighting_preset": "standard_room",
    "enable_tflite_fallback": true
  };

  /// Load configuration from asset JSON or fallback defaults
  static Future<void> initialize() async {
    try {
      final jsonString = await rootBundle.loadString('assets/config/app_config.json');
      _config = json.decode(jsonString);
    } catch (_) {
      // Use fallback defaults if asset file is not yet available
      _config = Map<String, dynamic>.from(_defaults);
    }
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
