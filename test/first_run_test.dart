import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/data/database/app_flags.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('a flag is unset on a new install and stays set once saved', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    expect(await AppFlags.isSet(AppFlags.tutorialSeen), isFalse);
    await AppFlags.set(AppFlags.tutorialSeen);
    await AppFlags.set(AppFlags.tutorialSeen);
    expect(await AppFlags.isSet(AppFlags.tutorialSeen), isTrue);
  });
}
