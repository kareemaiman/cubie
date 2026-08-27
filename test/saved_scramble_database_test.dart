import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/saved_scramble.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group("SQLite Saved Scrambles & Database Helper Tests", () {
    late DatabaseHelper dbHelper;

    setUp(() {
      dbHelper = DatabaseHelper();
    });

    test("Database auto-seeds classic presets", () async {
      final scrambles = await dbHelper.getAllScrambles();
      expect(scrambles.isNotEmpty, isTrue);

      final presets = scrambles.where((s) => s.isPreset).toList();
      expect(presets.length, greaterThanOrEqualTo(4));

      final names = presets.map((p) => p.name).toList();
      expect(names.any((n) => n.contains("Checkerboard")), isTrue);
      expect(names.any((n) => n.contains("Superflip")), isTrue);
    });

    test("Saving custom scramble persists to SQLite and can be retrieved", () async {
      final custom = SavedScramble(
        id: "test_custom_scramble_123",
        name: "My Custom Physical Scramble",
        createdAt: DateTime.now(),
        scannedFaces: {
          CubeColor.white: List.filled(9, CubeColor.white),
          CubeColor.yellow: List.filled(9, CubeColor.yellow),
          CubeColor.red: List.filled(9, CubeColor.red),
          CubeColor.green: List.filled(9, CubeColor.green),
          CubeColor.orange: List.filled(9, CubeColor.orange),
          CubeColor.blue: List.filled(9, CubeColor.blue),
        },
        centerScheme: {
          'U': CubeColor.white,
          'D': CubeColor.yellow,
          'F': CubeColor.green,
          'B': CubeColor.blue,
          'R': CubeColor.red,
          'L': CubeColor.orange,
        },
        singmasterString: "UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB",
        isPreset: false,
      );

      await dbHelper.saveScramble(custom);

      final all = await dbHelper.getAllScrambles();
      final found = all.firstWhere((s) => s.id == "test_custom_scramble_123");
      expect(found.name, equals("My Custom Physical Scramble"));
      expect(found.isPreset, isFalse);

      // Clean up / Delete
      final deletedCount = await dbHelper.deleteScramble("test_custom_scramble_123");
      expect(deletedCount, equals(1));
    });
  });
}
