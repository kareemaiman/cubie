import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/data/database/turn_speed_preference.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('the chosen turn speed is remembered', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper().database;

    for (final speed in [TurnSpeed.slow, TurnSpeed.fast, TurnSpeed.normal]) {
      await TurnSpeedPreference.choose(speed);
      TurnSpeedPreference.current = TurnSpeed.normal;
      await TurnSpeedPreference.load();
      expect(TurnSpeedPreference.current, speed);
    }
    expect(TurnSpeed.slow.duration, greaterThan(TurnSpeed.fast.duration));
  });
}
