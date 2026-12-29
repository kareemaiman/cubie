import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/data/database/database_helper.dart';
import 'package:rubiks_cube_solver/data/database/solve_times_store.dart';
import 'package:rubiks_cube_solver/domain/models/solve_time.dart';
import 'package:rubiks_cube_solver/presentation/screens/timer_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

SolveTime _solve(int ms, [Penalty penalty = Penalty.none]) =>
    SolveTime(milliseconds: ms, penalty: penalty, scramble: 'R U', date: DateTime(2026));

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await DatabaseHelper().database;
  });

  test('times are cut to hundredths', () {
    expect(SolveTime.format(9879), '9.87');
    expect(SolveTime.format(62050), '1:02.05');
    expect(_solve(10000, Penalty.plusTwo).label, '12.00+');
  });

  test('averages drop the best and worst solve', () {
    final stats = SolveStats([for (final ms in [10000, 30000, 12000, 11000, 1000]) _solve(ms)]);
    expect(stats.averageOf(5), '11.00');
    expect(stats.best, '1.00');
    expect(stats.averageOf(12), '–');
  });

  test('one DNF is dropped, two make the average a DNF', () {
    final one = [_solve(1, Penalty.dnf), _solve(10000), _solve(11000), _solve(12000), _solve(13000)];
    expect(SolveStats(one).averageOf(5), '12.00');
    final two = [_solve(1, Penalty.dnf), _solve(1, Penalty.dnf), _solve(11000), _solve(12000), _solve(13000)];
    expect(SolveStats(two).averageOf(5), 'DNF');
    expect(SolveStats(two).best, '11.00');
  });

  test('scrambles never repeat a face or sandwich one axis', () {
    final random = Random(5);
    const axes = 'UDRLFB';
    for (var round = 0; round < 500; round++) {
      final faces = [for (final turn in randomScramble(random).split(' ')) axes.indexOf(turn[0])];
      expect(faces, hasLength(20));
      for (var i = 1; i < faces.length; i++) {
        expect(faces[i], isNot(faces[i - 1]));
        if (i > 1 && faces[i] == faces[i - 2]) expect(faces[i] ~/ 2, isNot(faces[i - 1] ~/ 2));
      }
    }
  });

  test('solves are saved, changed and deleted', () async {
    final store = SolveTimesStore();
    await store.clear();
    final first = await store.add(_solve(10000));
    await store.add(_solve(20000));
    await store.setPenalty(first.id!, Penalty.plusTwo);
    expect([for (final s in await store.all()) s.label], ['20.00', '12.00+']);
    await store.delete(first.id!);
    expect(await store.all(), hasLength(1));
    await store.clear();
  });

  testWidgets('tap to inspect, hold, release to start, touch to stop', (tester) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(SolveTimesStore().clear);

    var now = Duration.zero;
    await tester.pumpWidget(MaterialApp(home: TimerScreen(clock: () => now)));
    await tester.pump();
    final pad = find.byKey(const Key('timer-pad'));
    String shown() => tester.widget<Text>(find.byKey(const Key('time'))).data!;

    await tester.tap(pad);
    await tester.pump();
    expect(shown(), '15');

    // Starting after 16 s of inspection costs two seconds
    now = const Duration(seconds: 16);
    var touch = await tester.startGesture(tester.getCenter(pad));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Let go to start'), findsOneWidget);
    await touch.up();
    await tester.pump();
    expect(find.byKey(const Key('scramble')), findsNothing);

    now = const Duration(seconds: 21);
    await tester.runAsync(() async {
      touch = await tester.startGesture(tester.getCenter(pad));
      await tester.pump();
      await touch.up();
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();

    expect(shown(), '7.00+');
    expect(find.text('Tap to start inspection'), findsOneWidget);
    final saved = await tester.runAsync(SolveTimesStore().all);
    expect(saved!.single.label, '7.00+');
  });

  testWidgets('letting go too early does not start the clock', (tester) async {
    tester.view.physicalSize = const Size(822, 1782);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: TimerScreen()));
    await tester.pump();
    await tester.tap(find.byType(Switch));
    await tester.pump();

    await tester.tap(find.byKey(const Key('timer-pad')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('scramble')), findsOneWidget);
    expect(find.text('Hold, then let go to start'), findsOneWidget);
  });
}
