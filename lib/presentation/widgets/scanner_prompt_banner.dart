import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/cube_color.dart';
import '../../core/i18n/translations.dart';

/// Presentation banner widget displaying orientation instructions and adjacent center references for the target scanning face.
class ScannerPromptBanner extends StatelessWidget {
  /// The target face color currently being scanned (e.g. WHITE, RED, etc.).
  final CubeColor targetColor;

  /// The 4 derived adjacent center colors in order: [TOP, RIGHT, BOTTOM, LEFT].
  final List<CubeColor> adjacents;

  /// Human-readable direction label (e.g. "Top", "Front", "Right", etc.).
  final String directionLabel;

  /// Reference top center color for physical alignment.
  final CubeColor topCenterColor;

  /// Scan order, and which of those faces are already captured.
  final List<CubeColor> steps;
  final Set<CubeColor> scannedColors;

  const ScannerPromptBanner({
    Key? key,
    required this.targetColor,
    required this.adjacents,
    required this.directionLabel,
    required this.topCenterColor,
    this.steps = const [],
    this.scannedColors = const {},
    Function(String, CubeColor)? onDirectionChanged, // Deprecated parameter kept for compatibility
  }) : super(key: key);

  String get _instruction {
    final name = tr(targetColor.name.toUpperCase());
    final up = targetColor == CubeColor.white || targetColor == CubeColor.yellow
        ? tr(topCenterColor.name.toUpperCase())
        : tr('WHITE');
    return tr('Show the {color} center, with {up} on top', {'color': name, 'up': up});
  }

  static Color _inkOn(CubeColor color) =>
      color == CubeColor.white || color == CubeColor.yellow ? Colors.black : Colors.white;

  @override
  Widget build(BuildContext context) {
    final color = Color(targetColor.hexValue);
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          if (steps.isNotEmpty) ...[
            Row(
              children: [
                for (final face in steps)
                  Expanded(
                    child: Container(
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: scannedColors.contains(face) || face == targetColor
                            ? Color(face.hexValue).withValues(alpha: face == targetColor ? 1 : 0.55)
                            : context.outline,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  targetColor.notation,
                  style: TextStyle(color: _inkOn(targetColor), fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('{color} FACE · {direction}', {
                        'color': tr(targetColor.name.toUpperCase()),
                        'direction': Translations.isArabic ? tr(directionLabel.toLowerCase()) : directionLabel.toUpperCase(),
                      }),
                      style: TextStyle(color: context.ink, fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(_instruction, style: TextStyle(color: context.ink70, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNeighbour(context, tr('Top'), adjacents[0]),
              _buildNeighbour(context, tr('Right'), adjacents[1]),
              _buildNeighbour(context, tr('Bottom'), adjacents[2]),
              _buildNeighbour(context, tr('Left'), adjacents[3]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNeighbour(BuildContext context, String label, CubeColor centerColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: Color(centerColor.hexValue),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: context.ink60, fontSize: 11.5)),
      ],
    );
  }
}
