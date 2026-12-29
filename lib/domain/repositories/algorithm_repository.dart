import 'dart:convert';

import '../models/cube_algorithm.dart';

/// The algorithms of assets/data/algorithms.json:
/// a repository of Rubik's Cube algorithms across 3 difficulty tiers:
/// 1. Beginner (Layer-by-Layer / LBL)
/// 2. Intermediate (2-Look CFOP)
/// 3. Advanced (Full CFOP & Speedcubing Triggers)
class AlgorithmRepository {
  static List<CubeAlgorithm> _algorithms = [];

  /// Replaces the library with the list in [json] (assets/data/algorithms.json).
  static void loadJson(String json) {
    _algorithms = [for (final entry in jsonDecode(json) as List) CubeAlgorithm.fromJson(entry as Map<String, dynamic>)];
  }

  /// Get all algorithms in the repository
  static List<CubeAlgorithm> getAllAlgorithms() => List.unmodifiable(_algorithms);

  /// Filter algorithms by difficulty level
  static List<CubeAlgorithm> getByLevel(AlgorithmLevel level) {
    return _algorithms.where((a) => a.level == level).toList();
  }

  /// Filter algorithms by search query
  static List<CubeAlgorithm> search(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return getAllAlgorithms();
    return _algorithms.where((a) {
      return a.name.toLowerCase().contains(clean) ||
             a.category.toLowerCase().contains(clean) ||
             a.moveSequenceString.toLowerCase().contains(clean) ||
             a.description.toLowerCase().contains(clean);
    }).toList();
  }

  /// Get distinct categories for a given level
  static List<String> getCategoriesForLevel(AlgorithmLevel level) {
    final categories = <String>{};
    for (final a in _algorithms) {
      if (a.level == level) {
        categories.add(a.category);
      }
    }
    return categories.toList();
  }
}
