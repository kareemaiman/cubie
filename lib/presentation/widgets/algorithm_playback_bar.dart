import 'package:flutter/material.dart';
import '../../core/i18n/translations.dart';
import '../../core/theme/app_theme.dart';

/// The row of moves of an algorithm. Tap one to jump to it; -1 is the setup.
class MoveRibbon extends StatelessWidget {
  final List<String> moves;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  const MoveRibbon({Key? key, required this.moves, required this.currentIndex, required this.onSelected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ltr(SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _pill(context, -1, tr('SETUP')),
          for (var i = 0; i < moves.length; i++) _pill(context, i, moves[i]),
        ],
      ),
    ));
  }

  Widget _pill(BuildContext context, int index, String label) {
    final isSetup = index < 0;
    final isCurrent = index == currentIndex;
    final isPassed = !isSetup && index < currentIndex;
    return GestureDetector(
      onTap: () => onSelected(index),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: isSetup ? 10 : 11, vertical: 8),
        margin: const EdgeInsets.only(right: 6),
        decoration: BoxDecoration(
          color: isCurrent ? context.accent : (isPassed ? context.surfaceHigh : context.surface),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSetup
                ? context.ink24
                : (isCurrent ? context.ink : (isPassed ? context.accent.withValues(alpha: 0.3) : context.ink12)),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isCurrent ? context.onAccent : context.ink,
            fontWeight: FontWeight.bold,
            fontSize: isSetup ? 11 : 13,
            fontFamily: isSetup ? null : 'monospace',
          ),
        ),
      ),
    );
  }
}

/// Back, play or pause, forward and the playback speed.
class PlaybackBar extends StatelessWidget {
  final bool isPlaying;
  final double speed;
  final VoidCallback onPrevious;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final ValueChanged<double> onSpeed;

  const PlaybackBar({
    Key? key,
    required this.isPlaying,
    required this.speed,
    required this.onPrevious,
    required this.onPlayPause,
    required this.onNext,
    required this.onSpeed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ltr(Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.skip_previous_rounded, color: context.ink, size: 28),
          onPressed: onPrevious,
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: context.accent,
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(14),
          ),
          onPressed: onPlayPause,
          child: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: context.onAccent, size: 28),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: Icon(Icons.skip_next_rounded, color: context.ink, size: 28),
          onPressed: onNext,
        ),
        const SizedBox(width: 14),
        PopupMenuButton<double>(
          initialValue: speed,
          tooltip: tr('Playback Speed'),
          onSelected: onSpeed,
          itemBuilder: (_) => [
            PopupMenuItem(value: 0.5, child: Text(tr('0.5x (Slow)'))),
            PopupMenuItem(value: 1.0, child: Text(tr('1.0x (Normal)'))),
            PopupMenuItem(value: 2.0, child: Text(tr('2.0x (Fast)'))),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: context.ink24),
            ),
            child: Text('${speed}x', style: TextStyle(color: context.accent, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
        ),
      ],
    ));
  }
}
