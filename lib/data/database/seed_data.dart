import 'dart:convert';

/// What a new database is filled with, from assets/data/presets.json.
class SeedData {
  static List<Map<String, dynamic>> scrambles = [];
  static Map<String, dynamic>? defaultProfile;

  static void loadJson(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    scrambles = List<Map<String, dynamic>>.from(data['scrambles'] as List);
    defaultProfile = data['defaultProfile'] as Map<String, dynamic>;
  }
}
