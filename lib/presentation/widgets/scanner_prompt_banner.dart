import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';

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

  const ScannerPromptBanner({
    Key? key,
    required this.targetColor,
    required this.adjacents,
    required this.directionLabel,
    required this.topCenterColor,
    Function(String, CubeColor)? onDirectionChanged, // Deprecated parameter kept for compatibility
  }) : super(key: key);

  String _getOrientationPrompt(CubeColor target) {
    final dirUpper = directionLabel.toUpperCase();
    final topUpper = topCenterColor.name.toUpperCase();
    switch (target) {
      case CubeColor.white:
        return "1. WHITE FACE ($dirUpper)\n• Hold WHITE center facing camera\n• Keep $topUpper face pointing UP";
      case CubeColor.yellow:
        return "4. YELLOW FACE ($dirUpper)\n• Rotate to show YELLOW center facing camera\n• Keep $topUpper face on TOP";
      default:
        final stepNum = target == CubeColor.white ? 1 :
                        target == CubeColor.red ? 2 :
                        target == CubeColor.green ? 3 :
                        target == CubeColor.yellow ? 4 :
                        target == CubeColor.orange ? 5 : 6;
        return "$stepNum. ${target.name.toUpperCase()} FACE ($dirUpper)\n• Rotate to show ${target.name.toUpperCase()} center facing camera\n• Keep WHITE face on TOP";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Color(targetColor.hexValue).withOpacity(0.2),
        border: Border.all(color: Color(targetColor.hexValue), width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Color(targetColor.hexValue),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    targetColor.notation,
                    style: TextStyle(
                      color: targetColor == CubeColor.white || targetColor == CubeColor.yellow ? Colors.black : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _getOrientationPrompt(targetColor),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDirectionBadge("TOP", adjacents[0]),
              _buildDirectionBadge("RIGHT", adjacents[1]),
              _buildDirectionBadge("BOTTOM", adjacents[2]),
              _buildDirectionBadge("LEFT", adjacents[3]),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionBadge(String label, CubeColor centerColor) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Color(centerColor.hexValue),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.white60, width: 1.2),
          ),
          child: Text(
            centerColor.name.toUpperCase(),
            style: TextStyle(
              color: centerColor == CubeColor.white || centerColor == CubeColor.yellow ? Colors.black : Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
