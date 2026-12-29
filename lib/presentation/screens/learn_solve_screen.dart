import 'dart:async';

import 'package:cuber/cuber.dart' as c;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/cube_color.dart';
import '../../solver/beginner_solver.dart';
import '../../solver/facelet_moves.dart';
import '../state/scanner_provider.dart';
import '../widgets/cube_3d_view.dart';
import '../widgets/move_text.dart';
import '../../core/i18n/translations.dart';

/// Walks through the whole beginner method, from the scanned cube to solved.
class LearnSolveScreen extends StatefulWidget {
  /// The cube to solve, in standard face colors. Without it, the last scanned
  /// cube is used, or a practice cube if there is none.
  final Map<CubeColor, List<CubeColor>>? faces;

  const LearnSolveScreen({Key? key, this.faces}) : super(key: key);

  @override
  State<LearnSolveScreen> createState() => _LearnSolveScreenState();
}

class _LearnSolveScreenState extends State<LearnSolveScreen> {
  static const _order = [
    CubeColor.white,
    CubeColor.red,
    CubeColor.green,
    CubeColor.yellow,
    CubeColor.orange,
    CubeColor.blue,
  ];
  static const _demoScramble = ['R', 'U2', "F'", 'L', 'D', "B'", 'R2', 'F', "U'", 'L2', 'D2', "R'"];

  late final Map<CubeColor, List<CubeColor>> _faces;
  late final Map<CubeColor, CubeColor> _colors;
  late final bool _isDemo;
  List<SolveStage> _stages = const [];
  List<String> _moves = const [];
  int _index = -1; // Last move done
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final scanner = Provider.of<ScannerProvider>(context, listen: false);
    final cube = widget.faces ??
        (scanner.validationResult?.isValid == true ? scanner.getStandardBoyScannedFaces() : null);
    _isDemo = cube == null;

    var state = c.Cube.solved.definition;
    if (cube == null) {
      state = FaceletMoves.applyAll(state, _demoScramble);
    } else {
      state = [for (final face in _order) ...cube[face]!.map((s) => s.notation)].join();
    }

    // The method starts with the top color's opposite face down, so the cube is
    // held upside down and the colors move with it.
    state = FaceletMoves.upsideDown(state);
    final own = scanner.fromStandardBoy;
    _colors = {
      CubeColor.white: own[CubeColor.yellow]!,
      CubeColor.yellow: own[CubeColor.white]!,
      CubeColor.red: own[CubeColor.orange]!,
      CubeColor.orange: own[CubeColor.red]!,
      CubeColor.green: own[CubeColor.green]!,
      CubeColor.blue: own[CubeColor.blue]!,
    };
    _faces = {
      for (var f = 0; f < 6; f++)
        _order[f]: [for (var i = 0; i < 9; i++) CubeColorUtils.fromNotation(state[f * 9 + i])],
    };

    try {
      _stages = BeginnerSolver().solve(state);
      _moves = [for (final stage in _stages) ...stage.moves];
    } on StateError catch (_) {
      // Leaves _stages empty, which the screen explains
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _name(CubeColor standard) => _colors[standard]!.name.toUpperCase();

  /// Stage and segment of the move to do next, and where that segment starts
  (int, SolveSegment, int) _locate(int move) {
    var start = 0;
    for (var s = 0; s < _stages.length; s++) {
      for (final segment in _stages[s].segments) {
        if (move < start + segment.moves.length) return (s, segment, start);
        start += segment.moves.length;
      }
    }
    final segment = _stages.expand((s) => s.segments).last;
    return (_stages.length - 1, segment, start - segment.moves.length);
  }

  void _go(int index) {
    setState(() => _index = index.clamp(-1, _moves.length - 1));
    if (_index == _moves.length - 1) _stop();
  }

  void _stop() {
    _timer?.cancel();
    if (mounted) setState(() => _timer = null);
  }

  void _togglePlay() {
    if (_timer != null) return _stop();
    if (_index == _moves.length - 1) _index = -1;
    setState(() => _timer = Timer.periodic(Duration(milliseconds: AppConfig.getInt('lesson_step_ms')), (_) => _go(_index + 1)));
  }

  /// Jumps to just before the next stage that needs any turns
  void _skipStage() {
    var end = 0;
    for (final stage in _stages) {
      end += stage.moves.length;
      if (end - 1 > _index) break;
    }
    _go(end - 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Learn to Solve'))),
      body: SafeArea(child: _moves.isEmpty ? _empty() : _lesson()),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _stages.isEmpty ? tr('These colors do not make a solvable cube. Scan it again.') : tr('This cube is already solved.'),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.ink70),
        ),
      ),
    );
  }

  Widget _lesson() {
    final done = _index == _moves.length - 1;
    final (stageIndex, segment, start) = _locate(_index + 1);
    final stage = _stages[stageIndex];
    final next = done ? '' : _moves[_index + 1];

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              Text(
                tr('Hold the cube with {top} on top and {front} facing you.', {
                  'top': tr(_name(CubeColor.white)),
                  'front': tr(_name(CubeColor.green)),
                }),
                style: TextStyle(color: context.ink, fontSize: 13, fontWeight: FontWeight.w700),
              ),
              if (_isDemo)
                Text(
                  tr('This is a practice cube. Scan yours first to solve your own.'),
                  style: TextStyle(color: context.ink54, fontSize: 12),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < _stages.length; i++)
                    Expanded(
                      child: Container(
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        color: done || i < stageIndex
                            ? context.success
                            : (i == stageIndex ? context.accent : context.outline),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _card([
                Text(
                  tr('Stage {n} of {total} · {title}', {'n': stageIndex + 1, 'total': _stages.length, 'title': tr(stage.title)}),
                  style: TextStyle(color: context.accent, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(tr(stage.goal), style: TextStyle(color: context.ink, fontSize: 13)),
                const SizedBox(height: 4),
                Text(tr(stage.howTo), style: TextStyle(color: context.ink60, fontSize: 12.5, height: 1.35)),
              ]),
              Center(
                child: Cube3DView(
                  scannedFaces: _faces,
                  colorMap: _colors,
                  moves: _moves,
                  currentMoveIndex: _index,
                  size: 220,
                ),
              ),
              _card([
                Text(
                  done ? tr('Solved!') : tr(segment.label),
                  style: TextStyle(color: context.ink, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ltr(Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < segment.moves.length; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: start + i == _index + 1 ? context.accent : context.surfaceHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          segment.moves[i],
                          style: TextStyle(
                            color: start + i <= _index ? context.ink38 : context.ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                )),
                if (!done) ...[
                  const SizedBox(height: 8),
                  Text(MoveText.describe(next, _colors), style: TextStyle(color: context.ink70, fontSize: 13)),
                ],
              ]),
            ],
          ),
        ),
        _controls(done),
      ],
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  Widget _controls(bool done) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ltr(Row(
        children: [
          Expanded(
            child: Text('${_index + 1} / ${_moves.length}', style: TextStyle(color: context.ink54, fontSize: 12)),
          ),
          IconButton(icon: const Icon(Icons.skip_previous_rounded), tooltip: tr('Back one turn'), onPressed: () => _go(_index - 1)),
          IconButton.filled(
            icon: Icon(_timer != null ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 30),
            tooltip: _timer != null ? tr('Pause') : tr('Play'),
            onPressed: _togglePlay,
          ),
          IconButton(icon: const Icon(Icons.skip_next_rounded), tooltip: tr('Next turn'), onPressed: () => _go(_index + 1)),
          Expanded(
            child: TextButton(
              onPressed: done ? null : _skipStage,
              child: Text(tr('Next stage'), textAlign: TextAlign.right),
            ),
          ),
        ],
      )),
    );
  }
}
