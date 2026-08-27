import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';
import '../../domain/models/cube_digital_twin.dart';
import '../../domain/models/cubie.dart';

/// 3D Vector for perspective projection math and 3-axis rotation
class Vector3D {
  final double x, y, z;
  const Vector3D(this.x, this.y, this.z);

  Vector3D rotateY(double angle) {
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);
    return Vector3D(x * cosA + z * sinA, y, -x * sinA + z * cosA);
  }

  Vector3D rotateX(double angle) {
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);
    return Vector3D(x, y * cosA - z * sinA, y * sinA + z * cosA);
  }

  Vector3D rotateZ(double angle) {
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);
    return Vector3D(x * cosA - y * sinA, x * sinA + y * cosA, z);
  }

  Offset project(double fov, double distance, Offset center) {
    final scale = fov / (distance + z);
    return Offset(center.dx + x * scale, center.dy + y * scale);
  }
}

/// Helper class for sorting 3D cubie faces by Z-depth
class _CubieFace3D {
  final Vector3D center;
  final Vector3D normal;
  final Vector3D rotatedNormal;
  final List<Vector3D> corners;
  final CubeColor? stickerColor;

  _CubieFace3D({
    required this.center,
    required this.normal,
    required this.rotatedNormal,
    required this.corners,
    this.stickerColor,
  });
}

/// Custom Painter rendering a physical 26-Cubie Digital Twin Rubik's Cube
/// with smooth physical slice turn rotational animation.
class Cube3DPainter extends CustomPainter {
  final Map<CubeColor, List<CubeColor>> scannedFaces;
  final Map<CubeColor, CubeColor>? colorMap;
  final double yaw;   // Rotation Y (radians)
  final double pitch; // Rotation X (radians)
  final String? activeMove;
  final double turnProgress; // 0.0 to 1.0 for smooth slice animation

  Cube3DPainter({
    required this.scannedFaces,
    this.colorMap,
    required this.yaw,
    required this.pitch,
    this.activeMove,
    this.turnProgress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const fov = 360.0;
    const distance = 450.0;

    const cubieSize = 38.0;
    const cubieSpacing = 41.0;
    const halfCubie = cubieSize / 2.0;
    const inset = 3.0; // Inset border for sticker over black cubie plastic body

    // Build the 26-cubie Digital Twin from scanned matrix
    final digitalTwin = CubeDigitalTwin.fromScannedFaces(scannedFaces, colorMap: colorMap);
    final faceList = <_CubieFace3D>[];

    // Standard 6 face normals
    final normals = [
      const Vector3i(0, -1, 0), // Top (U)
      const Vector3i(0, 1, 0),  // Bottom (D)
      const Vector3i(0, 0, 1),  // Front (F)
      const Vector3i(0, 0, -1), // Back (B)
      const Vector3i(1, 0, 0),  // Right (R)
      const Vector3i(-1, 0, 0), // Left (L)
    ];

    for (final cubie in digitalTwin.cubies) {
      double rawCx = cubie.position.x * cubieSpacing;
      double rawCy = cubie.position.y * cubieSpacing;
      double rawCz = cubie.position.z * cubieSpacing;

      for (final norm in normals) {
        // Base unrotated corner points
        late List<Vector3D> rawCorners;

        if (norm == const Vector3i(0, -1, 0)) { // U face
          rawCorners = [
            Vector3D(rawCx - halfCubie, rawCy - halfCubie, rawCz - halfCubie),
            Vector3D(rawCx + halfCubie, rawCy - halfCubie, rawCz - halfCubie),
            Vector3D(rawCx + halfCubie, rawCy - halfCubie, rawCz + halfCubie),
            Vector3D(rawCx - halfCubie, rawCy - halfCubie, rawCz + halfCubie),
          ];
        } else if (norm == const Vector3i(0, 1, 0)) { // D face
          rawCorners = [
            Vector3D(rawCx - halfCubie, rawCy + halfCubie, rawCz + halfCubie),
            Vector3D(rawCx + halfCubie, rawCy + halfCubie, rawCz + halfCubie),
            Vector3D(rawCx + halfCubie, rawCy + halfCubie, rawCz - halfCubie),
            Vector3D(rawCx - halfCubie, rawCy + halfCubie, rawCz - halfCubie),
          ];
        } else if (norm == const Vector3i(0, 0, 1)) { // F face
          rawCorners = [
            Vector3D(rawCx - halfCubie, rawCy - halfCubie, rawCz + halfCubie),
            Vector3D(rawCx + halfCubie, rawCy - halfCubie, rawCz + halfCubie),
            Vector3D(rawCx + halfCubie, rawCy + halfCubie, rawCz + halfCubie),
            Vector3D(rawCx - halfCubie, rawCy + halfCubie, rawCz + halfCubie),
          ];
        } else if (norm == const Vector3i(0, 0, -1)) { // B face
          rawCorners = [
            Vector3D(rawCx + halfCubie, rawCy - halfCubie, rawCz - halfCubie),
            Vector3D(rawCx - halfCubie, rawCy - halfCubie, rawCz - halfCubie),
            Vector3D(rawCx - halfCubie, rawCy + halfCubie, rawCz - halfCubie),
            Vector3D(rawCx + halfCubie, rawCy + halfCubie, rawCz - halfCubie),
          ];
        } else if (norm == const Vector3i(1, 0, 0)) { // R face
          rawCorners = [
            Vector3D(rawCx + halfCubie, rawCy - halfCubie, rawCz + halfCubie),
            Vector3D(rawCx + halfCubie, rawCy - halfCubie, rawCz - halfCubie),
            Vector3D(rawCx + halfCubie, rawCy + halfCubie, rawCz - halfCubie),
            Vector3D(rawCx + halfCubie, rawCy + halfCubie, rawCz + halfCubie),
          ];
        } else { // L face
          rawCorners = [
            Vector3D(rawCx - halfCubie, rawCy - halfCubie, rawCz - halfCubie),
            Vector3D(rawCx - halfCubie, rawCy - halfCubie, rawCz + halfCubie),
            Vector3D(rawCx - halfCubie, rawCy + halfCubie, rawCz + halfCubie),
            Vector3D(rawCx - halfCubie, rawCy + halfCubie, rawCz - halfCubie),
          ];
        }

        var vecNorm = Vector3D(norm.x.toDouble(), norm.y.toDouble(), norm.z.toDouble());
        var rawFaceCenter = Vector3D(
          rawCx + norm.x * halfCubie,
          rawCy + norm.y * halfCubie,
          rawCz + norm.z * halfCubie,
        );

        // Apply physical slice turning animation if this cubie is on the active turning slice
        if (activeMove != null && turnProgress < 1.0) {
          final animAngle = _calculateSliceAngle(cubie.position, activeMove!);
          if (animAngle != 0.0) {
            final currentAngle = animAngle * (1.0 - turnProgress);
            rawCorners = rawCorners.map((c) => _rotateVectorBySlice(c, activeMove!, currentAngle)).toList();
            vecNorm = _rotateVectorBySlice(vecNorm, activeMove!, currentAngle);
            rawFaceCenter = _rotateVectorBySlice(rawFaceCenter, activeMove!, currentAngle);
          }
        }

        // Camera perspective rotation
        final rotNorm = vecNorm.rotateY(yaw).rotateX(pitch);

        // Only draw faces facing towards the camera (Painter's algorithm)
        if (rotNorm.z < -0.05) {
          final projCorners = rawCorners.map((c) => c.rotateY(yaw).rotateX(pitch)).toList();
          final projCenter = rawFaceCenter.rotateY(yaw).rotateX(pitch);

          final stickerColor = cubie.stickers[norm];
          faceList.add(_CubieFace3D(
            center: projCenter,
            normal: vecNorm,
            rotatedNormal: rotNorm,
            corners: projCorners,
            stickerColor: stickerColor,
          ));
        }
      }
    }

    // Sort faces from back to front (highest Z first)
    faceList.sort((a, b) => b.center.z.compareTo(a.center.z));

    final plasticPaint = Paint()
      ..color = const Color(0xFF101018)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = const Color(0xFF000000)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Render sorted faces
    for (final face in faceList) {
      final polyPath = Path();
      final p0 = face.corners[0].project(fov, distance, center);
      polyPath.moveTo(p0.dx, p0.dy);
      for (int i = 1; i < face.corners.length; i++) {
        final pt = face.corners[i].project(fov, distance, center);
        polyPath.lineTo(pt.dx, pt.dy);
      }
      polyPath.close();

      // 1. Draw black plastic cubie base
      canvas.drawPath(polyPath, plasticPaint);
      canvas.drawPath(polyPath, borderPaint);

      // 2. Draw colorful facelet sticker if present
      if (face.stickerColor != null) {
        final stickerPath = Path();
        final centerProj = face.center.project(fov, distance, center);

        for (int i = 0; i < face.corners.length; i++) {
          final cornerProj = face.corners[i].project(fov, distance, center);
          final insetPt = Offset(
            cornerProj.dx + (centerProj.dx - cornerProj.dx) * 0.12,
            cornerProj.dy + (centerProj.dy - cornerProj.dy) * 0.12,
          );
          if (i == 0) {
            stickerPath.moveTo(insetPt.dx, insetPt.dy);
          } else {
            stickerPath.lineTo(insetPt.dx, insetPt.dy);
          }
        }
        stickerPath.close();

        final colorVal = face.stickerColor!.hexValue;
        final stickerPaint = Paint()
          ..color = Color(colorVal)
          ..style = PaintingStyle.fill;

        canvas.drawPath(stickerPath, stickerPaint);

        // Highlight active face with glowing border
        if (activeMove != null && _isFaceAffectedByMove(face.normal, activeMove!)) {
          final highlightPaint = Paint()
            ..color = Colors.amberAccent.withOpacity(0.4)
            ..strokeWidth = 1.5
            ..style = PaintingStyle.stroke;
          canvas.drawPath(stickerPath, highlightPaint);
        }
      }
    }
  }

  double _calculateSliceAngle(Vector3i pos, String move) {
    final face = move[0];
    final isDouble = move.contains('2');
    final isPrime = move.contains("'");
    final multiplier = isDouble ? 2.0 : (isPrime ? 1.0 : -1.0);

    switch (face) {
      case 'R': if (pos.x == 1) return multiplier * (math.pi / 2); break;
      case 'L': if (pos.x == -1) return -multiplier * (math.pi / 2); break;
      case 'U': if (pos.y == -1) return multiplier * (math.pi / 2); break;
      case 'D': if (pos.y == 1) return -multiplier * (math.pi / 2); break;
      case 'F': if (pos.z == 1) return multiplier * (math.pi / 2); break;
      case 'B': if (pos.z == -1) return -multiplier * (math.pi / 2); break;
    }
    return 0.0;
  }

  Vector3D _rotateVectorBySlice(Vector3D v, String move, double angle) {
    final face = move[0];
    switch (face) {
      case 'R':
      case 'L':
        return v.rotateX(angle);
      case 'U':
      case 'D':
        return v.rotateY(angle);
      case 'F':
      case 'B':
        return v.rotateZ(angle);
      default:
        return v;
    }
  }

  bool _isFaceAffectedByMove(Vector3D normal, String move) {
    final faceChar = move[0];
    switch (faceChar) {
      case 'U': return normal.y < -0.5;
      case 'D': return normal.y > 0.5;
      case 'F': return normal.z > 0.5;
      case 'B': return normal.z < -0.5;
      case 'R': return normal.x > 0.5;
      case 'L': return normal.x < -0.5;
      default: return false;
    }
  }

  @override
  bool shouldRepaint(covariant Cube3DPainter oldDelegate) {
    return oldDelegate.yaw != yaw ||
        oldDelegate.pitch != pitch ||
        oldDelegate.activeMove != activeMove ||
        oldDelegate.turnProgress != turnProgress ||
        oldDelegate.scannedFaces != scannedFaces;
  }
}
