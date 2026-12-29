import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/cube_algorithm.dart';
import '../../domain/models/cube_color.dart';
import 'cube_3d_view.dart';
import '../../core/i18n/translations.dart';

/// Animated illustration of one tutorial slide. Plays once, tap to replay.
class OnboardingVisual extends StatefulWidget {
  final String type;

  const OnboardingVisual({Key? key, required this.type}) : super(key: key);

  @override
  State<OnboardingVisual> createState() => _OnboardingVisualState();
}

class _OnboardingVisualState extends State<OnboardingVisual> with SingleTickerProviderStateMixin {
  /// Scan order, with the color that has to be on top for each face
  static const _scanSteps = [
    (CubeColor.white, CubeColor.blue),
    (CubeColor.red, CubeColor.white),
    (CubeColor.green, CubeColor.white),
    (CubeColor.yellow, CubeColor.green),
    (CubeColor.orange, CubeColor.white),
    (CubeColor.blue, CubeColor.white),
  ];

  static const _scramble = ['R', 'U', "F'", 'L', 'D2', "B'"];
  static const _trigger = ['R', 'U', "R'", "U'"];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final milliseconds = switch (widget.type) {
      'camera_grid' => 7200,
      'cube_intro' || 'solution_player' => 4200,
      _ => 1800,
    };
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: milliseconds))..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _controller.forward(from: 0),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => switch (widget.type) {
          'cube_intro' => _cube(_scramble),
          'solution_player' => _player(),
          'camera_grid' => _scan(),
          'orientation_compass' => _centers(),
          'manual_edit' => _fix(),
          _ => _ready(),
        },
      ),
    );
  }

  /// Index of the last move played: -1 before the first one
  int _moveIndex(int count) => (_controller.value * (count + 1)).floor().clamp(0, count) - 1;

  /// A cube that starts [moves] away from solved and turns until it is solved
  Widget _cube(List<String> moves) {
    final start = CubeAlgorithm(
      id: 'demo',
      name: 'demo',
      level: AlgorithmLevel.beginner,
      category: 'demo',
      moves: moves,
      description: '',
      recognitionPattern: '',
      fingerTricksTips: '',
    ).getInitialSetupFaces();
    return IgnorePointer(
      child: Cube3DView(scannedFaces: start, moves: moves, currentMoveIndex: _moveIndex(moves.length), size: 160),
    );
  }

  Widget _player() {
    final current = _moveIndex(_trigger.length);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _cube(_trigger),
        const SizedBox(width: 12),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _trigger.length; i++)
              Container(
                width: 44,
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding: const EdgeInsets.symmetric(vertical: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == current ? context.accent : context.surfaceHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_trigger[i], style: TextStyle(color: i == current ? context.onAccent : context.ink, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _scan() {
    final index = (_controller.value * _scanSteps.length).floor().clamp(0, _scanSteps.length - 1);
    final (face, top) = _scanSteps[index];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _swatch(top, width: 72, height: 10),
            const SizedBox(height: 6),
            _grid([for (var i = 0; i < 9; i++) i == 4 ? face : null], ring: face),
          ],
        ),
        const SizedBox(width: 20),
        SizedBox(
          width: 130,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tr('Face {n} of 6', {'n': index + 1}), style: TextStyle(color: context.ink54, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                tr('{color} center', {'color': tr(face.name.toUpperCase())}),
                style: TextStyle(color: context.ink, fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(tr('{color} on top', {'color': tr(top.name.toUpperCase())}), style: TextStyle(color: context.ink70, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  /// The unfolded cube, with the six centers appearing one after another
  Widget _centers() {
    const cells = [
      (CubeColor.white, 1, 0),
      (CubeColor.orange, 0, 1),
      (CubeColor.green, 1, 1),
      (CubeColor.red, 2, 1),
      (CubeColor.blue, 3, 1),
      (CubeColor.yellow, 1, 2),
    ];
    const side = 40.0;
    return SizedBox(
      width: side * 4,
      height: side * 3,
      child: Stack(
        children: [
          for (var i = 0; i < cells.length; i++)
            Positioned(
              left: cells[i].$2 * side,
              top: cells[i].$3 * side,
              child: Opacity(
                opacity: (_controller.value * cells.length - i).clamp(0.0, 1.0),
                child: _swatch(cells[i].$1, width: side - 4, height: side - 4),
              ),
            ),
        ],
      ),
    );
  }

  /// One misread sticker gets tapped and corrected
  Widget _fix() {
    final fixed = _controller.value > 0.7;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _grid(
          [for (var i = 0; i < 9; i++) i == 5 && !fixed ? CubeColor.orange : CubeColor.red],
          ring: fixed ? null : CubeColor.white,
          ringAt: 5,
        ),
        const SizedBox(height: 10),
        Text(
          fixed ? tr('Fixed') : tr('Tap the wrong sticker'),
          style: TextStyle(color: fixed ? context.success : context.ink70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _ready() {
    return Transform.scale(
      scale: Curves.easeOutBack.transform(_controller.value),
      child: Image.asset('assets/images/logo.png', width: 110, height: 110),
    );
  }

  Widget _swatch(CubeColor color, {required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: Color(color.hexValue), borderRadius: BorderRadius.circular(5)),
    );
  }

  /// 3x3 face; null cells are blank. [ring] outlines the cell at [ringAt].
  Widget _grid(List<CubeColor?> colors, {CubeColor? ring, int ringAt = 4}) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Wrap(
        spacing: 3,
        runSpacing: 3,
        children: [
          for (var i = 0; i < 9; i++)
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: colors[i] == null ? context.surfaceHigh : Color(colors[i]!.hexValue),
                borderRadius: BorderRadius.circular(5),
                border: ring != null && i == ringAt ? Border.all(color: Color(ring.hexValue), width: 3) : null,
              ),
            ),
        ],
      ),
    );
  }
}
