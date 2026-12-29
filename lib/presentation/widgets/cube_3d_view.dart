import 'package:flutter/material.dart';
import 'package:cuber/cuber.dart' as c;
import '../../data/database/turn_speed_preference.dart';
import '../../domain/models/cube_color.dart';
import 'cube_3d_painter.dart';

/// Managed Scanning Face Sequence (Up, Right, Front, Down, Left, Back)
const List<CubeColor> _scanOrder = [
  CubeColor.white,  // U
  CubeColor.red,    // R
  CubeColor.green,  // F
  CubeColor.yellow, // D
  CubeColor.orange, // L
  CubeColor.blue,   // B
];

/// Interactive Touch-Rotatable 3D Cube Projection View Widget
/// with Smooth Physics-Based Slice Turning Animations.
class Cube3DView extends StatefulWidget {
  final Map<CubeColor, List<CubeColor>> scannedFaces;
  final Map<CubeColor, CubeColor>? colorMap;
  final List<String> moves;
  final int currentMoveIndex;
  final double size;

  const Cube3DView({
    Key? key,
    required this.scannedFaces,
    this.colorMap,
    this.moves = const [],
    this.currentMoveIndex = 0,
    this.size = 280.0,
  }) : super(key: key);

  @override
  State<Cube3DView> createState() => _Cube3DViewState();
}

class _Cube3DViewState extends State<Cube3DView> with SingleTickerProviderStateMixin {
  double _yaw = 0.6;    // Default view: top, front and right faces
  String? _animatedMove;
  double _pitch = 0.4;  // Default X rotation angle

  late AnimationController _turnController;
  late Animation<double> _turnAnimation;

  @override
  void initState() {
    super.initState();
    _turnController = AnimationController(
      vsync: this,
      duration: TurnSpeedPreference.current.duration,
    );
    _turnAnimation = CurvedAnimation(
      parent: _turnController,
      curve: Curves.easeInOutCubic,
    );
    _turnController.value = 1.0;
  }

  @override
  void didUpdateWidget(covariant Cube3DView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final from = oldWidget.currentMoveIndex;
    final to = widget.currentMoveIndex;
    if (to == from) return;

    // Only single steps are animated. Stepping back turns the layer the other
    // way; a jump shows the new state at once.
    _animatedMove = null;
    if (to == from + 1 && to >= 0 && to < widget.moves.length) {
      _animatedMove = widget.moves[to];
    } else if (to == from - 1 && from >= 0 && from < widget.moves.length) {
      _animatedMove = _inverse(widget.moves[from]);
    }
    if (_animatedMove != null) {
      _turnController.duration = TurnSpeedPreference.current.duration;
      _turnController.forward(from: 0.0);
    }
  }

  static String _inverse(String move) {
    if (move.endsWith('2')) return move;
    return move.endsWith("'") ? move.substring(0, move.length - 1) : "$move'";
  }

  @override
  void dispose() {
    _turnController.dispose();
    super.dispose();
  }

  /// Compute animated facelet colors at current move step
  Map<CubeColor, List<CubeColor>> _getTransformedFacesAtStep() {
    final singmasterChars = <String>[];

    // Assemble 54 Singmaster facelet characters from scannedFaces
    for (final color in _scanOrder) {
      final facelets = widget.scannedFaces[color] ?? List.filled(9, color);
      for (final fc in facelets) {
        singmasterChars.add(fc.notation);
      }
    }

    var cube = c.Cube.from(singmasterChars.join(''));

    // Apply moves up to currentMoveIndex using cuber engine
    if (widget.moves.isNotEmpty && widget.currentMoveIndex >= 0) {
      final limit = (widget.currentMoveIndex + 1).clamp(0, widget.moves.length);
      for (int i = 0; i < limit; i++) {
        final moveStr = widget.moves[i];
        final moveEnum = c.Move.values.firstWhere(
          (m) => m.toString() == moveStr,
          orElse: () => c.Move.values.first,
        );
        cube = cube.move(moveEnum);
      }
    }

    // Reconstruct standard Map<CubeColor, List<CubeColor>> from cube definition
    final def = cube.definition;
    final result = <CubeColor, List<CubeColor>>{};
    int globalIdx = 0;

    for (final color in _scanOrder) {
      final colors = <CubeColor>[];
      for (int i = 0; i < 9; i++) {
        final char = def[globalIdx++];
        colors.add(_notationToColor(char));
      }
      result[color] = colors;
    }

    return result;
  }

  CubeColor _notationToColor(String char) {
    switch (char) {
      case 'U': return CubeColor.white;
      case 'R': return CubeColor.red;
      case 'F': return CubeColor.green;
      case 'D': return CubeColor.yellow;
      case 'L': return CubeColor.orange;
      case 'B': return CubeColor.blue;
      default: return CubeColor.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepFaces = _getTransformedFacesAtStep();
    return GestureDetector(
      onPanUpdate: (details) {
        setState(() {
          _yaw -= details.delta.dx * 0.01;
          _pitch += details.delta.dy * 0.01;
        });
      },
      child: AnimatedBuilder(
        animation: _turnAnimation,
        builder: (context, _) {
          return Container(
            width: widget.size,
            height: widget.size,
            color: Colors.transparent,
            child: CustomPaint(
              size: Size(widget.size, widget.size),
              painter: Cube3DPainter(
                scannedFaces: stepFaces,
                colorMap: widget.colorMap,
                yaw: _yaw,
                pitch: _pitch,
                activeMove: _animatedMove,
                turnProgress: _turnAnimation.value,
              ),
            ),
          );
        },
      ),
    );
  }
}
