import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/cube_color.dart';
import '../../vision/grid/scan_grid_geometry.dart';

/// Custom Painter drawing 3x3 target grid overlay on live camera preview
class CameraOverlayGridPainter extends CustomPainter {
  final CubeColor targetFaceColor;
  final List<CubeColor>? liveSampledColors;

  /// Width / height of the camera preview behind the grid
  final double previewAspect;

  CameraOverlayGridPainter({
    required this.targetFaceColor,
    required this.previewAspect,
    this.liveSampledColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final grid = ScanGridGeometry.gridRect(size, previewAspect);
    final gridSide = grid.width;
    final left = grid.left;
    final top = grid.top;

    final cellSide = gridSide / 3.0;

    // Dim everything around the grid so the cube stands out
    final frame = RRect.fromRectAndRadius(grid.inflate(6), const Radius.circular(18));
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(frame),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.5),
    );

    // One rounded outline per sticker
    final cellPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (int i = 0; i < 9; i++) {
      final cell = Rect.fromLTWH(left + (i % 3) * cellSide, top + (i ~/ 3) * cellSide, cellSide, cellSide);
      canvas.drawRRect(RRect.fromRectAndRadius(cell.deflate(3), const Radius.circular(10)), cellPaint);
    }

    // Corner brackets, as in the app logo
    final bracketPaint = Paint()
      ..color = AppTheme.accent
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.0;
    final outer = grid.inflate(6);
    const arm = 30.0;
    for (final corner in [outer.topLeft, outer.topRight, outer.bottomRight, outer.bottomLeft]) {
      final dx = corner.dx < outer.center.dx ? arm : -arm;
      final dy = corner.dy < outer.center.dy ? arm : -arm;
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy + dy)
          ..quadraticBezierTo(corner.dx, corner.dy, corner.dx + dx, corner.dy),
        bracketPaint,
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
          ..color = Color(color.hexValue).withValues(alpha: 0.9)
          ..style = PaintingStyle.fill;
        canvas.drawRRect(RRect.fromRectAndRadius(tileRect, const Radius.circular(4)), tilePaint);

        final tileBorder = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawRRect(RRect.fromRectAndRadius(tileRect, const Radius.circular(4)), tileBorder);
      }
    }

    // Ring in the target color: which face to hold up. The saved center is
    // always this color, whatever the live tile inside the ring reads.
    final ring = RRect.fromRectAndRadius(
      Rect.fromLTWH(left + cellSide + 5, top + cellSide + 5, cellSide - 10, cellSide - 10),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      ring,
      Paint()
        ..color = Color(targetFaceColor.hexValue)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0,
    );
  }

  @override
  bool shouldRepaint(covariant CameraOverlayGridPainter oldDelegate) {
    return oldDelegate.targetFaceColor != targetFaceColor ||
        oldDelegate.previewAspect != previewAspect ||
        oldDelegate.liveSampledColors != liveSampledColors;
  }
}
