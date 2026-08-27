import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';

/// Custom Painter drawing 3x3 target grid overlay on live camera preview
class CameraOverlayGridPainter extends CustomPainter {
  final CubeColor targetFaceColor;
  final List<CubeColor>? liveSampledColors;

  CameraOverlayGridPainter({
    required this.targetFaceColor,
    this.liveSampledColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridSide = size.width * 0.75;
    final left = (size.width - gridSide) / 2;
    final top = (size.height - gridSide) / 2.5;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final gridRect = Rect.fromLTWH(left, top, gridSide, gridSide);
    canvas.drawRect(gridRect, borderPaint);

    final cellSide = gridSide / 3.0;
    final innerPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (int i = 1; i < 3; i++) {
      // Vertical grid lines
      canvas.drawLine(
        Offset(left + i * cellSide, top),
        Offset(left + i * cellSide, top + gridSide),
        innerPaint,
      );
      // Horizontal grid lines
      canvas.drawLine(
        Offset(left, top + i * cellSide),
        Offset(left + gridSide, top + i * cellSide),
        innerPaint,
      );
    }

    // Draw 9 facelet tile preview indicators if live sampled colors are available
    if (liveSampledColors != null && liveSampledColors!.length == 9) {
      for (int i = 0; i < 9; i++) {
        final row = i ~/ 3;
        final col = i % 3;
        final color = liveSampledColors![i];

        final tileRect = Rect.fromLTWH(
          left + col * cellSide + cellSide * 0.25,
          top + row * cellSide + cellSide * 0.25,
          cellSide * 0.5,
          cellSide * 0.5,
        );

        final tilePaint = Paint()
          ..color = Color(color.hexValue).withOpacity(0.85)
          ..style = PaintingStyle.fill;
        canvas.drawRRect(RRect.fromRectAndRadius(tileRect, const Radius.circular(4)), tilePaint);

        final tileBorder = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawRRect(RRect.fromRectAndRadius(tileRect, const Radius.circular(4)), tileBorder);
      }
    } else {
      // Fallback center indicator box for target face
      final centerRect = Rect.fromLTWH(left + cellSide + 4, top + cellSide + 4, cellSide - 8, cellSide - 8);
      final centerPaint = Paint()
        ..color = Color(targetFaceColor.hexValue).withOpacity(0.8)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(RRect.fromRectAndRadius(centerRect, const Radius.circular(6)), centerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CameraOverlayGridPainter oldDelegate) {
    return oldDelegate.targetFaceColor != targetFaceColor ||
        oldDelegate.liveSampledColors != liveSampledColors;
  }
}
