import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';

/// 2D Cube Net Painter for displaying cube face state in solution viewer
class Cube2DPainter extends CustomPainter {
  final Map<CubeColor, List<CubeColor>> scannedFaces;
  final String? currentMove;

  /// Standard face colors to the user's cube colors
  final Map<CubeColor, CubeColor>? colorMap;

  Cube2DPainter({
    required this.scannedFaces,
    this.currentMove,
    this.colorMap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tileSize = size.width / 12.0;

    // Face offsets in standard 2D cross layout (U, L, F, R, B, D)
    final faceOffsets = {
      CubeColor.white: Offset(tileSize * 3, 0),             // U (Top)
      CubeColor.orange: Offset(0, tileSize * 3),           // L (Left)
      CubeColor.green: Offset(tileSize * 3, tileSize * 3),   // F (Front)
      CubeColor.red: Offset(tileSize * 6, tileSize * 3),     // R (Right)
      CubeColor.blue: Offset(tileSize * 9, tileSize * 3),    // B (Back)
      CubeColor.yellow: Offset(tileSize * 3, tileSize * 6),  // D (Bottom)
    };

    for (final entry in faceOffsets.entries) {
      final color = entry.key;
      final offset = entry.value;
      final facelets = scannedFaces[color] ?? List.filled(9, color);

      for (int i = 0; i < 9; i++) {
        final row = i ~/ 3;
        final col = i % 3;
        final rect = Rect.fromLTWH(
          offset.dx + col * tileSize,
          offset.dy + row * tileSize,
          tileSize - 1,
          tileSize - 1,
        );

        final paint = Paint()
          ..color = Color((colorMap?[facelets[i]] ?? facelets[i]).hexValue)
          ..style = PaintingStyle.fill;
        canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(2)), paint);

        final border = Paint()
          ..color = Colors.black45
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawRect(rect, border);
      }
    }
  }

  @override
  bool shouldRepaint(covariant Cube2DPainter oldDelegate) {
    return oldDelegate.scannedFaces != scannedFaces || oldDelegate.currentMove != currentMove;
  }
}
