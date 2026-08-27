import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/cube_algorithm.dart';
import '../../domain/models/cube_color.dart';
import '../state/scanner_provider.dart';
import '../widgets/cube_3d_view.dart';

/// Full-Screen Interactive 3D Algorithm Visualizer and Step-by-Step Player
/// Supports switching between Target Case Setup and Active Scrambled Cube
class AlgorithmVisualizerScreen extends StatefulWidget {
  final CubeAlgorithm algorithm;

  const AlgorithmVisualizerScreen({
    Key? key,
    required this.algorithm,
  }) : super(key: key);

  @override
  State<AlgorithmVisualizerScreen> createState() => _AlgorithmVisualizerScreenState();
}

class _AlgorithmVisualizerScreenState extends State<AlgorithmVisualizerScreen> {
  late Map<CubeColor, List<CubeColor>> _targetSetupFaces;
  bool _useActiveScrambledCube = false;
  int _currentMoveIndex = -1; // -1 means starting scrambled pre-state before move 0
  bool _isPlaying = false;
  Timer? _playbackTimer;
  double _playbackSpeed = 1.0; // 1 move/sec
  bool _loopPlayback = false;

  @override
  void initState() {
    super.initState();
    _targetSetupFaces = widget.algorithm.getInitialSetupFaces();
  }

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
      if (_currentMoveIndex >= widget.algorithm.moves.length - 1) {
        _currentMoveIndex = -1;
      }
      setState(() => _isPlaying = true);
      _startPlaybackTimer();
    }
  }

  void _startPlaybackTimer() {
    _playbackTimer?.cancel();
    final intervalMs = (1000 / _playbackSpeed).round();
    _playbackTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (_currentMoveIndex < widget.algorithm.moves.length - 1) {
        setState(() => _currentMoveIndex++);
      } else {
        if (_loopPlayback) {
          setState(() => _currentMoveIndex = -1);
        } else {
          _playbackTimer?.cancel();
          setState(() => _isPlaying = false);
        }
      }
    });
  }

  void _nextMove() {
    if (_currentMoveIndex < widget.algorithm.moves.length - 1) {
      setState(() => _currentMoveIndex++);
    }
  }

  void _prevMove() {
    if (_currentMoveIndex >= 0) {
      setState(() => _currentMoveIndex--);
    }
  }

  void _reset() {
    _playbackTimer?.cancel();
    setState(() {
      _isPlaying = false;
      _currentMoveIndex = -1;
    });
  }

  String _getMoveExplanation(String move) {
    if (move.isEmpty) return "Initial State (Pre-Algorithm)";
    final face = move[0];
    final isDouble = move.contains('2');
    final isPrime = move.contains("'");

    String faceName = "Face";
    switch (face) {
      case 'U': faceName = "Up (White)"; break;
      case 'D': faceName = "Down (Yellow)"; break;
      case 'F': faceName = "Front (Green)"; break;
      case 'B': faceName = "Back (Blue)"; break;
      case 'R': faceName = "Right (Red)"; break;
      case 'L': faceName = "Left (Orange)"; break;
    }

    if (isDouble) {
      return "Rotate $faceName face 180° (Half Turn)";
    } else if (isPrime) {
      return "Rotate $faceName face 90° Counter-Clockwise (Prime)";
    } else {
      return "Rotate $faceName face 90° Clockwise";
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanner = Provider.of<ScannerProvider>(context, listen: false);
    final activeFaces = _useActiveScrambledCube ? scanner.getStandardBoyScannedFaces() : _targetSetupFaces;

    final currentMove = _currentMoveIndex >= 0 && _currentMoveIndex < widget.algorithm.moves.length
        ? widget.algorithm.moves[_currentMoveIndex]
        : "";
    final isDone = _currentMoveIndex == widget.algorithm.moves.length - 1;

    return Scaffold(
      backgroundColor: const Color(0xFF12121D),
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: Text(
          widget.algorithm.name,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E1E2C),
        actions: [
          IconButton(
            icon: Icon(
              _loopPlayback ? Icons.repeat_one_rounded : Icons.repeat_rounded,
              color: _loopPlayback ? Colors.amberAccent : Colors.white60,
            ),
            tooltip: "Toggle Loop Playback",
            onPressed: () => setState(() => _loopPlayback = !_loopPlayback),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.cyanAccent),
            tooltip: "Reset Algorithm",
            onPressed: _reset,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              // Cube Mode Selector: Target Setup Case vs Active Scrambled Cube
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _useActiveScrambledCube = false;
                          _reset();
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: !_useActiveScrambledCube ? const Color(0xFF6C63FF) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text(
                              "Target Case Setup",
                              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() {
                          _useActiveScrambledCube = true;
                          _reset();
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: _useActiveScrambledCube ? const Color(0xFF00E676) : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              "Active Scrambled Cube",
                              style: TextStyle(
                                color: _useActiveScrambledCube ? Colors.black : Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3D Cube Projection Player
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A28),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    Cube3DView(
                      scannedFaces: activeFaces,
                      moves: widget.algorithm.moves,
                      currentMoveIndex: _currentMoveIndex,
                      size: 230,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Drag in 3D to rotate perspective",
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Active Move Callout Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDone ? const Color(0xFF00E676) : const Color(0xFF6C63FF).withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDone ? const Color(0xFF00E676).withOpacity(0.2) : const Color(0xFF6C63FF).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          isDone ? "✓" : (currentMove.isNotEmpty ? currentMove : "•"),
                          style: TextStyle(
                            color: isDone ? const Color(0xFF00E676) : Colors.amberAccent,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isDone
                                ? "Algorithm Complete!"
                                : "Move ${_currentMoveIndex + 1} of ${widget.algorithm.moveCount}",
                            style: TextStyle(
                              color: isDone ? const Color(0xFF00E676) : Colors.white54,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isDone ? "Case resolved successfully" : _getMoveExplanation(currentMove),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Move Ribbon Selector
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Start pill
                    GestureDetector(
                      onTap: () => setState(() => _currentMoveIndex = -1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: _currentMoveIndex == -1 ? const Color(0xFF6C63FF) : const Color(0xFF1E1E2C),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Text("SETUP", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    ...List.generate(widget.algorithm.moves.length, (idx) {
                      final move = widget.algorithm.moves[idx];
                      final isCurrent = idx == _currentMoveIndex;
                      final isPassed = idx < _currentMoveIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _currentMoveIndex = idx),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? Colors.amberAccent
                                : (isPassed ? const Color(0xFF2E2E44) : const Color(0xFF1E1E2C)),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isCurrent ? Colors.white : (isPassed ? Colors.amberAccent.withOpacity(0.3) : Colors.white12),
                            ),
                          ),
                          child: Text(
                            move,
                            style: TextStyle(
                              color: isCurrent ? Colors.black : Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Playback Control Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 28),
                    onPressed: _prevMove,
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(14),
                    ),
                    onPressed: _togglePlayPause,
                    child: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 28),
                    onPressed: _nextMove,
                  ),
                  const SizedBox(width: 14),
                  PopupMenuButton<double>(
                    initialValue: _playbackSpeed,
                    tooltip: "Playback Speed",
                    onSelected: (s) {
                      setState(() => _playbackSpeed = s);
                      if (_isPlaying) _startPlaybackTimer();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 0.5, child: Text("0.5x (Slow)")),
                      PopupMenuItem(value: 1.0, child: Text("1.0x (Normal)")),
                      PopupMenuItem(value: 2.0, child: Text("2.0x (Fast)")),
                    ],
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2C),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        "${_playbackSpeed}x",
                        style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Pro Tips & Finger Tricks Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2C),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.touch_app_rounded, color: Colors.amberAccent, size: 18),
                        SizedBox(width: 8),
                        Text(
                          "Finger Tricks & Execution",
                          style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.algorithm.fingerTricksTips,
                      style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.35),
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 6),
                    const Text(
                      "Recognition Guide:",
                      style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.algorithm.recognitionPattern,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
