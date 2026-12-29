import 'package:sqflite/sqflite.dart';
import '../../domain/models/solve_time.dart';
import 'database_helper.dart';
import 'schema.dart';

/// Timed solves, kept in the app database.
class SolveTimesStore {
  static const _table = Schema.solveTimes;

  Future<Database> _open() async {
    final db = await DatabaseHelper().database;
    await db.execute(Schema.createSolveTimes);
    return db;
  }

  /// Newest first
  Future<List<SolveTime>> all() async {
    final db = await _open();
    final rows = await db.query(_table, orderBy: 'id DESC');
    return [
      for (final row in rows)
        SolveTime(
          id: row['id'] as int,
          milliseconds: row['milliseconds'] as int,
          penalty: Penalty.values[row['penalty'] as int],
          scramble: row['scramble'] as String,
          date: DateTime.fromMillisecondsSinceEpoch(row['date'] as int),
        ),
    ];
  }

  Future<SolveTime> add(SolveTime solve) async {
    final db = await _open();
    final id = await db.insert(_table, {
      'milliseconds': solve.milliseconds,
      'penalty': solve.penalty.index,
      'scramble': solve.scramble,
      'date': solve.date.millisecondsSinceEpoch,
    });
    return solve.copyWith(id: id);
  }

  Future<void> setPenalty(int id, Penalty penalty) async {
    final db = await _open();
    await db.update(_table, {'penalty': penalty.index}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(int id) async {
    final db = await _open();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clear() async {
    final db = await _open();
    await db.delete(_table);
  }
}
