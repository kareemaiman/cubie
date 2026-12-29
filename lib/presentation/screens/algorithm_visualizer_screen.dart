import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/cube_algorithm.dart';
import '../../domain/models/cube_color.dart';
import '../state/scanner_provider.dart';
import '../widgets/algorithm_guide.dart';
import '../widgets/algorithm_playback_bar.dart';
import '../widgets/cube_3d_view.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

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
    if (move.isEmpty) return tr("Initial State (Pre-Algorithm)");
    final colors = Provider.of<ScannerProvider>(context, listen: false).fromStandardBoy;
    const sides = {
      'U': ('Up', CubeColor.white),
      'D': ('Down', CubeColor.yellow),
      'F': ('Front', CubeColor.green),
      'B': ('Back', CubeColor.blue),
      'R': ('Right', CubeColor.red),
      'L': ('Left', CubeColor.orange),
    };
    final (side, standard) = sides[move[0]]!;
    final color = (colors[standard] ?? standard).name;
    final face = tr('{side} ({color})', {
      'side': tr(side == 'Back' ? 'back' : side),
      'color': Translations.isArabic ? tr(color) : '${color[0].toUpperCase()}${color.substring(1)}',
    });
    if (move.contains('2')) return tr('Rotate {face} face 180° (Half Turn)', {'face': face});
    if (move.contains("'")) return tr('Rotate {face} face 90° Counter-Clockwise (Prime)', {'face': face});
    return tr('Rotate {face} face 90° Clockwise', {'face': face});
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
      backgroundColor: context.bg,
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: Text(
          tr(widget.algorithm.name),
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _loopPlayback ? Icons.repeat_one_rounded : Icons.repeat_rounded,
              color: _loopPlayback ? context.accent : context.ink60,
            ),
            tooltip: tr("Toggle Loop Playback"),
            onPressed: () => setState(() => _loopPlayback = !_loopPlayback),
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: context.accent),
            tooltip: tr("Reset Algorithm"),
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
                  color: context.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.ink12),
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
                            color: !_useActiveScrambledCube ? context.accent : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              tr("Target Case Setup"),
                              style: TextStyle(color: !_useActiveScrambledCube ? context.onAccent : context.ink, fontSize: 12, fontWeight: FontWeight.bold),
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
                            color: _useActiveScrambledCube ? context.success : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              tr("Active Scrambled Cube"),
                              style: TextStyle(
                                color: _useActiveScrambledCube ? context.onAccent : context.ink70,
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
                  color: context.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: context.ink10),
                ),
                child: Column(
                  children: [
                    Cube3DView(
                      scannedFaces: activeFaces,
                      colorMap: scanner.fromStandardBoy,
                      moves: widget.algorithm.moves,
                      currentMoveIndex: _currentMoveIndex,
                      size: 230,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tr("Drag in 3D to rotate perspective"),
                      style: TextStyle(color: context.ink38, fontSize: 11),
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
                  color: context.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDone ? context.success : context.accent.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isDone ? context.success.withOpacity(0.2) : context.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          isDone ? "✓" : (currentMove.isNotEmpty ? currentMove : "•"),
                          style: TextStyle(
                            color: isDone ? context.success : context.accent,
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
                                ? tr("Algorithm Complete!")
                                : tr('Move {n} of {total}', {'n': _currentMoveIndex + 1, 'total': widget.algorithm.moveCount}),
                            style: TextStyle(
                              color: isDone ? context.success : context.ink54,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isDone ? tr("Case resolved successfully") : _getMoveExplanation(currentMove),
                            style: TextStyle(
                              color: context.ink,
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

              MoveRibbon(
                moves: widget.algorithm.moves,
                currentIndex: _currentMoveIndex,
                onSelected: (index) => setState(() => _currentMoveIndex = index),
              ),
              const SizedBox(height: 14),
              PlaybackBar(
                isPlaying: _isPlaying,
                speed: _playbackSpeed,
                onPrevious: _prevMove,
                onPlayPause: _togglePlayPause,
                onNext: _nextMove,
                onSpeed: (speed) {
                  setState(() => _playbackSpeed = speed);
                  if (_isPlaying) _startPlaybackTimer();
                },
              ),
              const SizedBox(height: 16),

              AlgorithmGuide(
                algorithm: widget.algorithm,
                colors: scanner.fromStandardBoy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
