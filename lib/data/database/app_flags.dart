import '../../core/utils/logger.dart';
import 'database_helper.dart';
import 'schema.dart';

/// Small yes/no facts about this install, kept in the app database.
class AppFlags {
  static const tutorialSeen = 'tutorial_seen';
  static const _table = Schema.flags;

  static Future<bool> isSet(String name) async {
    final db = await DatabaseHelper().database;
    await db.execute(Schema.createFlags);
    final rows = await db.query(_table, where: 'name = ?', whereArgs: [name]);
    return rows.isNotEmpty;
  }

  static Future<void> set(String name) async {
    try {
      final db = await DatabaseHelper().database;
      await db.execute(Schema.createFlags);
      await db.rawInsert('INSERT OR IGNORE INTO $_table (name) VALUES (?)', [name]);
    } catch (e) {
      AppLogger.warning('Could not save flag $name: $e', tag: 'AppFlags');
    }
  }

  static Future<void> clear(String name) async {
    try {
      final db = await DatabaseHelper().database;
      await db.execute(Schema.createFlags);
      await db.delete(_table, where: 'name = ?', whereArgs: [name]);
    } catch (e) {
      AppLogger.warning('Could not clear flag $name: $e', tag: 'AppFlags');
    }
  }
}
