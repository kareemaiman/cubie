import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';
import '../../solver/kociemba_solver.dart';
import '../widgets/cube_2d_painter.dart';
import '../widgets/cube_3d_view.dart';

/// Solution Viewer Screen
/// Allows playback and step-by-step guidance for calculated Rubik's Cube solution moves.
/// Features Step 0 (Initial Scramble Preview) and smooth animated 3D playback.
class SolutionViewerScreen extends StatefulWidget {
  final SolutionResult solution;
  final Map<CubeColor, List<CubeColor>> scannedFaces;
  final Map<CubeColor, List<CubeColor>> stdScannedFaces;
  final Map<CubeColor, CubeColor> colorMap;

  const SolutionViewerScreen({
    Key? key,
    required this.solution,
    required this.scannedFaces,
    required this.stdScannedFaces,
    required this.colorMap,
  }) : super(key: key);

  @override
  State<SolutionViewerScreen> createState() => _SolutionViewerScreenState();
}

class _SolutionViewerScreenState extends State<SolutionViewerScreen> {
  // Step 0 represents initial unmanipulated scramble state; Step k executes move k-1
  int _currentStepIndex = 0;
  bool _isPlaying = false;
  bool _is3DMode = true;
  Timer? _playbackTimer;
  double _playbackSpeed = 1.0; // 1 move per second

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _playbackTimer?.cancel();
      setState(() => _isPlaying = false);
    } else {
      if (_currentStepIndex >= widget.solution.moves.length) {
        _currentStepIndex = 0;
      }
      setState(() => _isPlaying = true);
      _startPlaybackTimer();
    }
  }

  void _startPlaybackTimer() {
    _playbackTimer?.cancel();
    final intervalMs = (1000 / _playbackSpeed).round();
    _playbackTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (_currentStepIndex < widget.solution.moves.length) {
        setState(() => _currentStepIndex++);
      } else {
        _playbackTimer?.cancel();
        setState(() => _isPlaying = false);
      }
    });
  }

  void _nextMove() {
    if (_currentStepIndex < widget.solution.moves.length) {
      setState(() => _currentStepIndex++);
    }
  }

  void _prevMove() {
    if (_currentStepIndex > 0) {
      setState(() => _currentStepIndex--);
    }
  }

  String _getMoveInstruction(String move) {
    if (move.isEmpty || move == 'START') {
      return "Initial Scrambled State — Ready for Move 1";
    }
    if (move == 'Solved!') {
      return "Cube is completely solved!";
    }

    final faceChar = move[0];
    CubeColor stdColor;
    switch (faceChar) {
      case 'U': stdColor = CubeColor.white; break;
      case 'R': stdColor = CubeColor.red; break;
      case 'F': stdColor = CubeColor.green; break;
      case 'D': stdColor = CubeColor.yellow; break;
      case 'L': stdColor = CubeColor.orange; break;
      case 'B': stdColor = CubeColor.blue; break;
      default: stdColor = CubeColor.white; break;
    }

    final mappedColor = widget.colorMap[stdColor] ?? stdColor;
    final colorName = mappedColor.name.toUpperCase();

    final isDouble = move.contains('2');
    final isPrime = move.contains("'");

    if (isDouble) {
      return "Rotate $colorName Face 180° (Half Turn)";
    } else if (isPrime) {
      return "Rotate $colorName Face 90° Counter-Clockwise (Prime)";
    } else {
      return "Rotate $colorName Face 90° Clockwise";
    }
  }

  @override
  Widget build(BuildContext context) {
    final moves = widget.solution.moves;
    final isInitial = _currentStepIndex == 0;
    final isComplete = _currentStepIndex == moves.length;

    final currentMoveStr = isInitial
        ? "START"
        : (isComplete && moves.isEmpty ? "Solved!" : moves[_currentStepIndex - 1]);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', width: 28, height: 28),
            const SizedBox(width: 10),
            const Flexible(
              child: Text(
                "Cubie Solution",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E1E2C),
        actions: [
          IconButton(
            icon: Icon(_is3DMode ? Icons.view_compact : Icons.threed_rotation),
            onPressed: () => setState(() => _is3DMode = !_is3DMode),
            tooltip: _is3DMode ? "Switch to 2D Net View" : "Switch to 3D Touch View",
          ),
        ],
      ),
      backgroundColor: const Color(0xFF12121D),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Helpful Guide Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.15),
                border: Border.all(color: Colors.amber, width: 1.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.touch_app, color: Colors.amber, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Rotate the indicated face color for each step. Drag 3D view to inspect.",
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Current Move & Step Explanation Box
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2D44),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isComplete ? const Color(0xFF00E676) : Colors.white24,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    isInitial
                        ? "Step 0 of ${moves.length} (Starting Position)"
                        : (isComplete ? "Step ${moves.length} of ${moves.length} (Solved!)" : "Step $_currentStepIndex of ${moves.length}"),
                    style: TextStyle(
                      color: isComplete ? const Color(0xFF00E676) : Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentMoveStr,
                    style: TextStyle(
                      color: isComplete ? const Color(0xFF00E676) : (isInitial ? Colors.cyanAccent : Colors.amberAccent),
                      fontSize: isInitial ? 32 : 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _getMoveInstruction(currentMoveStr),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // 3D / 2D Visual Cube Renderer Area
            Expanded(
              child: Center(
                child: _is3DMode
                    ? Cube3DView(
                        scannedFaces: widget.stdScannedFaces,
                        colorMap: widget.colorMap,
                        moves: moves,
                        currentMoveIndex: _currentStepIndex - 1, // -1 passes Step 0 unscrambled
                        size: 260,
                      )
                    : CustomPaint(
                        size: const Size(300, 220),
                        painter: Cube2DPainter(
                          scannedFaces: widget.stdScannedFaces,
                          currentMove: currentMoveStr,
                        ),
                      ),
              ),
            ),
            // Playback Controls Panel
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E2C),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Speed: ${_playbackSpeed}x",
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Slider(
                        value: _playbackSpeed,
                        min: 0.5,
                        max: 3.0,
                        divisions: 5,
                        activeColor: const Color(0xFF6C63FF),
                        onChanged: (val) {
                          setState(() => _playbackSpeed = val);
                          if (_isPlaying) _startPlaybackTimer();
                        },
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.skip_previous, size: 32),
                        color: _currentStepIndex > 0 ? Colors.white : Colors.white24,
                        onPressed: _currentStepIndex > 0 ? _prevMove : null,
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(16),
                          backgroundColor: const Color(0xFF6C63FF),
                        ),
                        onPressed: _togglePlayPause,
                        child: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next, size: 32),
                        color: _currentStepIndex < moves.length ? Colors.white : Colors.white24,
                        onPressed: _currentStepIndex < moves.length ? _nextMove : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
