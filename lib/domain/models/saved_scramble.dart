import 'dart:convert';
import 'cube_color.dart';

/// Represents a saved physical or pattern Rubik's Cube state stored in SQLite
class SavedScramble {
  final String id;
  final String name;
  final DateTime createdAt;
  final Map<CubeColor, List<CubeColor>> scannedFaces;
  final Map<String, CubeColor> centerScheme;
  final String singmasterString;
  final bool isPreset;

  const SavedScramble({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.scannedFaces,
    required this.centerScheme,
    required this.singmasterString,
    this.isPreset = false,
  });

  /// Convert SQLite row map to [SavedScramble]
  factory SavedScramble.fromMap(Map<String, dynamic> map) {
    // Decode scanned faces
    final facesRaw = jsonDecode(map['scanned_faces_json'] as String) as Map<String, dynamic>;
    final scannedFaces = <CubeColor, List<CubeColor>>{};
    for (final entry in facesRaw.entries) {
      final colorKey = CubeColor.values.firstWhere((c) => c.name == entry.key);
      final listRaw = entry.value as List<dynamic>;
      final stickers = listRaw.map((s) => CubeColor.values.firstWhere((c) => c.name == s)).toList();
      scannedFaces[colorKey] = stickers;
    }

    // Decode center scheme
    final centerRaw = jsonDecode(map['center_scheme_json'] as String) as Map<String, dynamic>;
    final centerScheme = <String, CubeColor>{};
    for (final entry in centerRaw.entries) {
      centerScheme[entry.key] = CubeColor.values.firstWhere((c) => c.name == entry.value);
    }

    return SavedScramble(
      id: map['id'] as String,
      name: map['name'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      scannedFaces: scannedFaces,
      centerScheme: centerScheme,
      singmasterString: map['singmaster_string'] as String,
      isPreset: (map['is_preset'] as int? ?? 0) == 1,
    );
  }

  /// Convert [SavedScramble] to SQLite row map
  Map<String, dynamic> toMap() {
    final facesMap = <String, List<String>>{};
    for (final entry in scannedFaces.entries) {
      facesMap[entry.key.name] = entry.value.map((c) => c.name).toList();
    }

    final centerMap = <String, String>{};
    for (final entry in centerScheme.entries) {
      centerMap[entry.key] = entry.value.name;
    }

    return {
      'id': id,
      'name': name,
      'created_at': createdAt.millisecondsSinceEpoch,
      'scanned_faces_json': jsonEncode(facesMap),
      'center_scheme_json': jsonEncode(centerMap),
      'singmaster_string': singmasterString,
      'is_preset': isPreset ? 1 : 0,
    };
  }
}
