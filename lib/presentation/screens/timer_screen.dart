import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/logger.dart';
import '../../data/database/solve_times_store.dart';
import '../../domain/models/solve_time.dart';
import '../widgets/solve_history.dart';
import '../../core/i18n/translations.dart';

enum _Phase { idle, inspecting, running }

/// Speedcubing timer: hold the pad, let go to start, touch to stop.
class TimerScreen extends StatefulWidget {
  /// Time since some fixed moment. Replaced in tests.
  final Duration Function()? clock;

  const TimerScreen({Key? key, this.clock}) : super(key: key);

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final _holdToStart = Duration(milliseconds: AppConfig.getInt('timer_hold_ms'));
  final _inspectionSeconds = AppConfig.getInt('timer_inspection_seconds');
  final _scrambleLength = AppConfig.getInt('scramble_length');

  final _store = SolveTimesStore();
  final _random = Random();
  final _stopwatch = Stopwatch()..start();

  List<SolveTime> _solves = [];
  late String _scramble = randomScramble(_random, length: _scrambleLength);
  _Phase _phase = _Phase.idle;
  bool _inspection = true;
  bool _ready = false;
  bool _ignoreRelease = false;
  Penalty _penalty = Penalty.none; // Earned during inspection
  Duration _since = Duration.zero; // Start of inspection or solve
  Timer? _ticker;
  Timer? _arming;
  late final Future<void> _loading;

  Duration get _now => widget.clock?.call() ?? _stopwatch.elapsed;
  Duration get _elapsed => _now - _since;

  @override
  void initState() {
    super.initState();
    _loading = _run(() async {
      final saved = await _store.all();
      // A solve may already have been timed while this was loading
      if (mounted) setState(() => _solves = [..._solves, ...saved]);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _arming?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      AppLogger.warning('Solve times unavailable: $e', tag: 'TimerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Could not save or load times.'))));
      }
    }
  }

  void _tick() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 30), (_) => setState(() {}));
  }

  void _down() {
    if (_phase == _Phase.running) return _finish();
    // With inspection on, the first touch only starts the countdown
    if (_phase == _Phase.idle && _inspection) return;
    _arming?.cancel();
    _arming = Timer(_holdToStart, () => setState(() => _ready = true));
    setState(() {});
  }

  void _up() {
    _arming?.cancel();
    _arming = null;
    if (_ignoreRelease) {
      _ignoreRelease = false;
    } else if (_ready) {
      _start();
    } else if (_phase == _Phase.idle && _inspection) {
      _since = _now;
      setState(() => _phase = _Phase.inspecting);
      _tick();
    } else {
      setState(() {});
    }
  }

  void _cancel() {
    _arming?.cancel();
    _arming = null;
    _ignoreRelease = false;
    setState(() => _ready = false);
  }

  void _start() {
    final inspected = _phase == _Phase.inspecting ? _elapsed : Duration.zero;
    // Competition rules: 2 s over the limit is still a +2, beyond that a DNF
    final limit = Duration(seconds: _inspectionSeconds);
    final cutoff = limit + const Duration(seconds: 2);
    _penalty = inspected > cutoff
        ? Penalty.dnf
        : (inspected > limit ? Penalty.plusTwo : Penalty.none);
    _since = _now;
    setState(() {
      _ready = false;
      _phase = _Phase.running;
    });
    _tick();
  }

  void _finish() {
    final solve = SolveTime(
      milliseconds: _elapsed.inMilliseconds,
      penalty: _penalty,
      scramble: _scramble,
      date: DateTime.now(),
    );
    _ticker?.cancel();
    _ignoreRelease = true; // The touch that stopped the clock is still down
    setState(() {
      _phase = _Phase.idle;
      _solves = [solve, ..._solves];
      _scramble = randomScramble(_random, length: _scrambleLength);
    });
    _run(() async {
      await _loading; // So that the load cannot list this solve a second time
      final saved = await _store.add(solve);
      if (mounted) setState(() => _solves = [for (final s in _solves) identical(s, solve) ? saved : s]);
    });
  }

  void _setPenalty(SolveTime solve, Penalty penalty) {
    setState(() => _solves = [for (final s in _solves) s.id == solve.id ? s.copyWith(penalty: penalty) : s]);
    _run(() => _store.setPenalty(solve.id!, penalty));
  }

  void _delete(SolveTime solve) {
    setState(() => _solves = _solves.where((s) => s.id != solve.id).toList());
    _run(() => _store.delete(solve.id!));
  }

  void _clear() {
    setState(() => _solves = []);
    _run(_store.clear);
  }

  String get _display {
    switch (_phase) {
      case _Phase.running:
        return SolveTime.format(_elapsed.inMilliseconds);
      case _Phase.inspecting:
        final left = _inspectionSeconds - _elapsed.inSeconds;
        return left > 0 ? '$left' : (_elapsed > Duration(seconds: _inspectionSeconds + 2) ? 'DNF' : '+2');
      case _Phase.idle:
        return _solves.isEmpty ? '0.00' : _solves.first.label;
    }
  }

  String get _hint {
    if (_phase == _Phase.running) return tr('Touch to stop');
    if (_ready) return tr('Let go to start');
    if (_arming != null) return tr('Keep holding…');
    if (_phase == _Phase.inspecting) return tr('Inspect, then hold to get ready');
    return _inspection ? tr('Tap to start inspection') : tr('Hold, then let go to start');
  }

  @override
  Widget build(BuildContext context) {
    final running = _phase == _Phase.running;
    final stats = SolveStats(_solves);
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Timer')),
        actions: [
          Center(child: Text(tr('{n} s inspection', {'n': _inspectionSeconds}), style: TextStyle(color: context.ink60, fontSize: 12))),
          Switch(
            value: _inspection,
            onChanged: _phase == _Phase.idle ? (on) => setState(() => _inspection = on) : null,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!running)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  _scramble,
                  textDirection: TextDirection.ltr,
                  key: const Key('scramble'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.ink, fontSize: 17, height: 1.5, fontWeight: FontWeight.w600),
                ),
              ),
            Expanded(flex: 3, child: _pad()),
            if (!running) ...[
              _statsRow(stats),
              Expanded(
                flex: 2,
                child: SolveHistory(solves: _solves, onPenalty: _setPenalty, onDelete: _delete, onClear: _clear),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pad() {
    final color = _ready ? context.success : (_arming != null ? Colors.redAccent : context.ink);
    return Listener(
      key: const Key('timer-pad'),
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => _down(),
      onPointerUp: (_) => _up(),
      onPointerCancel: (_) => _cancel(),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(24)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  _display,
                  textDirection: TextDirection.ltr,
                  key: const Key('time'),
                  style: TextStyle(
                    color: color,
                    fontSize: 80,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            Text(_hint, style: TextStyle(color: context.ink54, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _statsRow(SolveStats stats) {
    Widget stat(String label, String value) => Expanded(
          child: Column(
            children: [
              Text(label, style: TextStyle(color: context.ink54, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(color: context.accent, fontSize: 16, fontWeight: FontWeight.w800)),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          stat(tr('Best'), stats.best),
          stat(tr('Ao5'), stats.averageOf(5)),
          stat(tr('Ao12'), stats.averageOf(12)),
          stat(tr('Mean'), stats.mean),
          stat(tr('Solves'), '${_solves.length}'),
        ],
      ),
    );
  }
}
