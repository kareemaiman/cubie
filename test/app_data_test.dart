import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/core/config/app_config.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/data/database/seed_data.dart';
import 'package:rubiks_cube_solver/domain/repositories/algorithm_repository.dart';
import 'package:rubiks_cube_solver/presentation/screens/onboarding_slide_data.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('the config file and the fallback values agree', () {
    final file = jsonDecode(File('assets/config/app_config.json').readAsStringSync());
    expect(file, AppConfig.defaults);
  });

  test('algorithms have unique ids and moves in cube notation', () {
    final all = AlgorithmRepository.getAllAlgorithms();
    expect(all, isNotEmpty);
    expect({for (final a in all) a.id}, hasLength(all.length));
    for (final a in all) {
      for (final move in a.moves) {
        expect(move, matches(RegExp(r"^[URFDLB]['2]?$")), reason: a.id);
      }
    }
  });

  test('every slide names a known icon', () {
    final names = [for (final s in jsonDecode(File('assets/data/guide.json').readAsStringSync()) as List) s['icon']];
    final slides = OnboardingSlideRepository.getSlides();
    expect(slides, hasLength(names.length));
    expect({for (final s in slides) s.icon}, hasLength(names.toSet().length));
  });

  test('a new database gets the preset cubes and the default profile', () async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final db = await DatabaseHelper().database;
    expect(await db.query(DatabaseHelper.tableScrambles), hasLength(SeedData.scrambles.length));
    expect(await db.query(DatabaseHelper.tableColorProfiles), hasLength(1));
  });
}
