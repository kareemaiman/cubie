import '../../core/utils/logger.dart';
import 'database_helper.dart';

/// Small yes/no facts about this install, kept in the app database.
class AppFlags {
  static const tutorialSeen = 'tutorial_seen';
  static const _table = 'app_flags';

  static Future<bool> isSet(String name) async {
    final db = await DatabaseHelper().database;
    await db.execute('CREATE TABLE IF NOT EXISTS $_table (name TEXT PRIMARY KEY)');
    final rows = await db.query(_table, where: 'name = ?', whereArgs: [name]);
    return rows.isNotEmpty;
  }

  static Future<void> set(String name) async {
    try {
      final db = await DatabaseHelper().database;
      await db.execute('CREATE TABLE IF NOT EXISTS $_table (name TEXT PRIMARY KEY)');
      await db.rawInsert('INSERT OR IGNORE INTO $_table (name) VALUES (?)', [name]);
    } catch (e) {
      AppLogger.warning('Could not save flag $name: $e', tag: 'AppFlags');
    }
  }
}
