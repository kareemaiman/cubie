import 'dart:math';

/// A time penalty, as in competition rules.
enum Penalty { none, plusTwo, dnf }

/// One timed solve.
class SolveTime {
  final int? id;
  final int milliseconds;
  final Penalty penalty;
  final String scramble;
  final DateTime date;

  const SolveTime({
    this.id,
    required this.milliseconds,
    required this.scramble,
    required this.date,
    this.penalty = Penalty.none,
  });

  /// The time that counts, or null for a solve that did not finish (DNF).
  int? get result => switch (penalty) {
        Penalty.none => milliseconds,
        Penalty.plusTwo => milliseconds + 2000,
        Penalty.dnf => null,
      };

  String get label => switch (penalty) {
        Penalty.none => format(milliseconds),
        Penalty.plusTwo => '${format(result!)}+',
        Penalty.dnf => 'DNF',
      };

  SolveTime copyWith({int? id, Penalty? penalty}) => SolveTime(
        id: id ?? this.id,
        milliseconds: milliseconds,
        scramble: scramble,
        date: date,
        penalty: penalty ?? this.penalty,
      );

  /// e.g. 9.87 or 1:02.05. Cut to hundredths, not rounded.
  static String format(int milliseconds) {
    final hundredths = milliseconds ~/ 10;
    final minutes = hundredths ~/ 6000;
    final seconds = (hundredths % 6000) ~/ 100;
    final rest = (hundredths % 100).toString().padLeft(2, '0');
    return minutes > 0 ? '$minutes:${seconds.toString().padLeft(2, '0')}.$rest' : '$seconds.$rest';
  }
}

/// Records over a list of solves given newest first.
class SolveStats {
  final List<SolveTime> solves;
  const SolveStats(this.solves);

  String get best {
    final times = [for (final s in solves) s.result].whereType<int>();
    return times.isEmpty ? '–' : SolveTime.format(times.reduce(min));
  }

  /// Mean of every finished solve
  String get mean {
    final times = [for (final s in solves) s.result].whereType<int>().toList();
    return times.isEmpty ? '–' : SolveTime.format(times.fold(0, (a, b) => a + b) ~/ times.length);
  }

  /// Average of the last [count] solves without the best and the worst one.
  /// A DNF counts as the worst, so two of them make the average a DNF.
  String averageOf(int count) {
    if (solves.length < count) return '–';
    final times = [for (final s in solves.take(count)) s.result];
    final finished = times.whereType<int>().toList()..sort();
    if (finished.length < count - 1) return 'DNF';
    final counted = finished.sublist(1, count - 1);
    return SolveTime.format((counted.fold(0, (a, b) => a + b) / counted.length).round());
  }
}

/// Random turns, never undoing or repeating the turn before.
String randomScramble(Random random, {int length = 20}) {
  const faces = 'UDRLFB';
  const suffixes = ['', "'", '2'];
  final turns = <int>[];
  while (turns.length < length) {
    final face = random.nextInt(6);
    // Opposite faces share an axis (indices 0-1, 2-3, 4-5) and commute
    final repeats = turns.isNotEmpty && turns.last == face;
    final sandwiched = turns.length > 1 && turns.last ~/ 2 == face ~/ 2 && turns[turns.length - 2] == face;
    if (!repeats && !sandwiched) turns.add(face);
  }
  return [for (final face in turns) '${faces[face]}${suffixes[random.nextInt(3)]}'].join(' ');
}
