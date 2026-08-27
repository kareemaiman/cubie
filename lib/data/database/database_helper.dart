import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;
import 'package:cuber/cuber.dart' as c;
import '../../core/utils/logger.dart';
import '../../domain/models/cube_color.dart';
import '../../domain/models/saved_scramble.dart';

/// SQLite Database Manager for persistent cube scrambles, color calibration baselines, and presets
class DatabaseHelper {
  static const _dbName = 'cubie_database.db';
  static const _dbVersion = 2;
  static const tableScrambles = 'saved_scrambles';
  static const tableColorProfiles = 'color_calibrations';

  static DatabaseHelper? _instance;
  Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  /// Get active SQLite database instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Enable FFI for desktop (Windows/Linux/macOS) or Unit Tests
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS || Platform.environment.containsKey('FLUTTER_TEST'))) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    String path;
    if (kIsWeb || (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS && !Platform.environment.containsKey('FLUTTER_TEST'))) {
      final dbPath = await getDatabasesPath();
      path = p.join(dbPath, _dbName);
    } else {
      path = inMemoryDatabasePath;
    }

    AppLogger.info('Initializing SQLite database at: $path', tag: 'DatabaseHelper');

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    AppLogger.info('Creating SQLite table $tableScrambles...', tag: 'DatabaseHelper');
    await db.execute('''
      CREATE TABLE $tableScrambles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        scanned_faces_json TEXT NOT NULL,
        center_scheme_json TEXT NOT NULL,
        singmaster_string TEXT NOT NULL,
        is_preset INTEGER NOT NULL DEFAULT 0
      )
    ''');

    AppLogger.info('Creating SQLite table $tableColorProfiles...', tag: 'DatabaseHelper');
    await db.execute('''
      CREATE TABLE $tableColorProfiles (
        id TEXT PRIMARY KEY,
        profile_name TEXT NOT NULL,
        calibrated_rgb_json TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        updated_at INTEGER NOT NULL
      )
    ''');

    // Auto-seed classic presets and default color profile
    await _seedPresets(db);
    await _seedDefaultColorProfile(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      AppLogger.info('Upgrading SQLite schema to v2 (adding $tableColorProfiles)...', tag: 'DatabaseHelper');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $tableColorProfiles (
          id TEXT PRIMARY KEY,
          profile_name TEXT NOT NULL,
          calibrated_rgb_json TEXT NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1,
          updated_at INTEGER NOT NULL
        )
      ''');
      await _seedDefaultColorProfile(db);
    }
  }

  Future<void> _seedDefaultColorProfile(Database db) async {
    final defaultRGB = {
      'white': [255, 255, 255],
      'yellow': [255, 220, 0],
      'red': [230, 20, 40],
      'green': [0, 200, 90],
      'orange': [255, 120, 0],
      'blue': [0, 100, 240],
    };

    await db.insert(
      tableColorProfiles,
      {
        'id': 'default_cube_profile',
        'profile_name': 'Default Cube Profile',
        'calibrated_rgb_json': jsonEncode(defaultRGB),
        'is_active': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> _seedPresets(Database db) async {
    AppLogger.info('Seeding classic Rubik\'s Cube presets into SQLite...', tag: 'DatabaseHelper');

    final presets = [
      _createPreset(
        id: 'preset_checkerboard',
        name: 'Checkerboard Pattern',
        singmaster: 'UDUDUDUDURLRLRLRLRFBFBFBFBFDUDUDUDUDLRLRLRLRLBFBFBFBFB',
      ),
      _createPreset(
        id: 'preset_superflip',
        name: 'Superflip (God\'s Number 20 Moves)',
        singmaster: 'UBULURUFURFRBRDRFUFLFRFDFDFDLDRDBDLBLFLBLULBDBDFDLDDDB',
      ),
      _createPreset(
        id: 'preset_cube_in_cube',
        name: 'Cube in a Cube',
        singmaster: 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB',
      ),
      _createPreset(
        id: 'preset_six_spots',
        name: 'Six-Spots Center Pattern',
        singmaster: 'RRRRRRRRRGGGGGGGGGOOOOOOOOOYYYYYYYYYBBBBBBBBBWWWWWWWWW',
      ),
    ];

    for (final p in presets) {
      await db.insert(tableScrambles, p.toMap());
    }
  }

  SavedScramble _createPreset({
    required String id,
    required String name,
    required String singmaster,
  }) {
    const scanOrder = [
      CubeColor.white,  // U
      CubeColor.red,    // R
      CubeColor.green,  // F
      CubeColor.yellow, // D
      CubeColor.orange, // L
      CubeColor.blue,   // B
    ];

    final faces = <CubeColor, List<CubeColor>>{};
    for (int f = 0; f < 6; f++) {
      final faceColor = scanOrder[f];
      final stickers = <CubeColor>[];
      for (int i = 0; i < 9; i++) {
        stickers.add(CubeColorUtils.fromNotation(singmaster[f * 9 + i]));
      }
      faces[faceColor] = stickers;
    }

    return SavedScramble(
      id: id,
      name: name,
      createdAt: DateTime.now(),
      scannedFaces: faces,
      centerScheme: {
        'U': CubeColor.white,
        'D': CubeColor.yellow,
        'F': CubeColor.green,
        'B': CubeColor.blue,
        'R': CubeColor.red,
        'L': CubeColor.orange,
      },
      singmasterString: singmaster,
      isPreset: true,
    );
  }

  // --- Scramble Operations ---

  Future<void> saveScramble(SavedScramble scramble) async {
    final db = await database;
    await db.insert(
      tableScrambles,
      scramble.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    AppLogger.info('Saved scramble \'${scramble.name}\' (ID: ${scramble.id}) to SQLite', tag: 'DatabaseHelper');
  }

  Future<List<SavedScramble>> getAllScrambles() async {
    final db = await database;
    final rows = await db.query(
      tableScrambles,
      orderBy: 'is_preset ASC, created_at DESC',
    );
    return rows.map((r) => SavedScramble.fromMap(r)).toList();
  }

  Future<int> deleteScramble(String id) async {
    final db = await database;
    final count = await db.delete(
      tableScrambles,
      where: 'id = ? AND is_preset = 0',
      whereArgs: [id],
    );
    AppLogger.info('Deleted scramble ID: $id (Rows affected: $count)', tag: 'DatabaseHelper');
    return count;
  }

  // --- Color Calibration Profile Operations ---

  /// Save or update a calibrated color profile and set it as active
  Future<void> saveColorProfile({
    required String id,
    required String profileName,
    required Map<CubeColor, List<int>> baselines,
  }) async {
    final db = await database;
    final jsonMap = <String, List<int>>{};
    for (final entry in baselines.entries) {
      jsonMap[entry.key.name] = entry.value;
    }

    // Set other profiles as inactive
    await db.update(tableColorProfiles, {'is_active': 0});

    await db.insert(
      tableColorProfiles,
      {
        'id': id,
        'profile_name': profileName,
        'calibrated_rgb_json': jsonEncode(jsonMap),
        'is_active': 1,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    AppLogger.info('Saved calibrated color profile \'$profileName\' to SQLite', tag: 'DatabaseHelper');
  }

  /// Retrieve the currently active calibrated color baseline map
  Future<Map<CubeColor, List<int>>?> getActiveColorProfile() async {
    final db = await database;
    final rows = await db.query(
      tableColorProfiles,
      where: 'is_active = 1',
      limit: 1,
    );

    if (rows.isEmpty) return null;
    final jsonStr = rows.first['calibrated_rgb_json'] as String;
    final rawMap = jsonDecode(jsonStr) as Map<String, dynamic>;

    final result = <CubeColor, List<int>>{};
    for (final entry in rawMap.entries) {
      final color = CubeColor.values.firstWhere((c) => c.name == entry.key);
      final rgbList = (entry.value as List<dynamic>).map((e) => e as int).toList();
      result[color] = rgbList;
    }
    return result;
  }

  /// Get all saved color calibration profiles
  Future<List<Map<String, dynamic>>> getAllColorProfiles() async {
    final db = await database;
    return await db.query(
      tableColorProfiles,
      orderBy: 'updated_at DESC',
    );
  }

  /// Delete a custom color calibration profile
  Future<int> deleteColorProfile(String id) async {
    final db = await database;
    return await db.delete(
      tableColorProfiles,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

