import 'package:flutter/material.dart';
import '../../domain/models/cube_algorithm.dart';
import '../screens/algorithm_visualizer_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Card widget presenting a single [CubeAlgorithm] with metadata badges,
/// move notation tags, and a direct "Visualize 3D" launch trigger.
class AlgorithmCardWidget extends StatelessWidget {
  final CubeAlgorithm algorithm;

  const AlgorithmCardWidget({
    Key? key,
    required this.algorithm,
  }) : super(key: key);

  Color _getLevelColor(BuildContext context, AlgorithmLevel level) {
    switch (level) {
      case AlgorithmLevel.beginner:
        return context.success; // Vibrant Green
      case AlgorithmLevel.intermediate:
        return context.accent; // Amber
      case AlgorithmLevel.advanced:
        return const Color(0xFFE040FB); // Neon Purple / Pink
    }
  }

  String _getLevelTitle(AlgorithmLevel level) {
    switch (level) {
      case AlgorithmLevel.beginner:
        return tr("BEGINNER");
      case AlgorithmLevel.intermediate:
        return tr("INTERMEDIATE");
      case AlgorithmLevel.advanced:
        return tr("ADVANCED");
    }
  }

  @override
  Widget build(BuildContext context) {
    final levelColor = _getLevelColor(context, algorithm.level);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.ink12, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Badges and Step Count
            Row(
              children: [
                // Level Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: levelColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: levelColor.withOpacity(0.6)),
                  ),
                  child: Text(
                    _getLevelTitle(algorithm.level),
                    style: TextStyle(
                      color: levelColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: Translations.spacing(0.8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Category Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.ink.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tr(algorithm.category),
                    style: TextStyle(
                      color: context.ink70,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  tr('{n} moves', {'n': algorithm.moveCount}),
                  style: TextStyle(
                    color: context.ink38,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Algorithm Name
            Text(
              tr(algorithm.name),
              style: TextStyle(
                color: context.ink,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Moves Ribbon Chips
            ltr(Wrap(
              spacing: 5,
              runSpacing: 5,
              children: algorithm.moves.map((move) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: context.surfaceHigh,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: context.ink24),
                  ),
                  child: Text(
                    move,
                    style: TextStyle(
                      color: context.accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'monospace',
                    ),
                  ),
                );
              }).toList(),
            )),
            const SizedBox(height: 10),

            // Description
            Text(
              tr(algorithm.description),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.ink70,
                fontSize: 12.5,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),

            // Bottom Action: Visualize 3D Button
            SizedBox(
              width: double.infinity,
              height: 38,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.accent,
                  foregroundColor: context.onAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 2,
                ),
                icon: const Icon(Icons.view_in_ar_rounded, size: 18),
                label: Text(
                  tr("VISUALIZE IN 3D"),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    letterSpacing: Translations.spacing(0.5),
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AlgorithmVisualizerScreen(algorithm: algorithm),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
