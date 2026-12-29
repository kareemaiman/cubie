import 'dart:typed_data';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:cuber/cuber.dart' as c;
import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/vision/color/sticker_classifier.dart';
import 'package:rubiks_cube_solver/vision/grid/reading_smoother.dart';
import 'package:rubiks_cube_solver/vision/grid/scan_grid_geometry.dart';
import 'package:rubiks_cube_solver/vision/hsv/yuv_color_sampler.dart';

const _stickerRgb = {
  CubeColor.white: [235, 235, 235],
  CubeColor.yellow: [235, 210, 20],
  CubeColor.red: [200, 25, 40],
  CubeColor.green: [10, 170, 80],
  CubeColor.orange: [240, 110, 15],
  CubeColor.blue: [15, 90, 210],
};

/// Sticker color as seen under a light with the given per-channel strength
List<int> _lit(CubeColor color, double r, double g, double b) => [
      (_stickerRgb[color]![0] * r).round(),
      (_stickerRgb[color]![1] * g).round(),
      (_stickerRgb[color]![2] * b).round(),
    ];

/// A grey frame with optional pure-white glare pixels scattered over it
CameraImage _frame({required int luma, int glareEvery = 0}) {
  const width = 120, height = 80;
  final y = Uint8List(width * height)..fillRange(0, width * height, luma);
  if (glareEvery > 0) {
    for (int i = 0; i < y.length; i += glareEvery) {
      y[i] = 255;
    }
  }
  final chroma = Uint8List(width * height ~/ 4)
    ..fillRange(0, width * height ~/ 4, 128);
  Map<String, dynamic> plane(Uint8List bytes, int stride) =>
      {'bytes': bytes, 'bytesPerRow': stride, 'bytesPerPixel': 1};
  return CameraImage.fromPlatformData({
    'format': 35,
    'width': width,
    'height': height,
    'planes': [plane(y, width), plane(chroma, 60), plane(chroma, 60)],
  });
}

void main() {
  test('dim light does not change which color a sticker reads as', () {
    for (final color in CubeColor.values) {
      final rgb = _lit(color, 0.35, 0.35, 0.35);
      expect(StickerClassifier.classify(rgb), color, reason: '$rgb');
    }
  });

  test('glare pixels do not shift a reading', () {
    const grid = Rect.fromLTWH(0.2, 0.2, 0.6, 0.6);
    final readings = YUVColorSampler.sampleGrid(_frame(luma: 90, glareEvery: 7), grid);
    expect(readings, List.filled(9, [90, 90, 90]));
  });

  test('one bad frame is outvoted by the others', () {
    final smoother = ReadingSmoother();
    final good = List.filled(9, [200, 20, 30]);
    smoother.add(good);
    smoother.add(List.filled(9, [255, 255, 255]));
    expect(smoother.add(good), good);
  });

  test('sampled cells are the cells drawn on screen', () {
    const area = Size(400, 500);
    const aspect = 0.75; // portrait preview, 375 x 500
    final drawn = ScanGridGeometry.gridRect(area, aspect);
    final sampled = ScanGridGeometry.gridInPreview(area, aspect);
    final preview = ScanGridGeometry.previewRect(area, aspect);

    expect(preview.left + sampled.left * preview.width, closeTo(drawn.left, 0.001));
    expect(preview.top + sampled.top * preview.height, closeTo(drawn.top, 0.001));
    expect(sampled.width * preview.width, closeTo(drawn.width, 0.001));
    expect(sampled.height * preview.height, closeTo(drawn.height, 0.001));
  });

  test('the six centers correct a warm dim light after the last face', () async {
    final scramble = c.Cube.solved
        .move(c.Move.right)
        .move(c.Move.up)
        .move(c.Move.front)
        .definition;
    const order = [
      CubeColor.white,
      CubeColor.red,
      CubeColor.green,
      CubeColor.yellow,
      CubeColor.orange,
      CubeColor.blue,
    ];
    final truth = {
      for (int f = 0; f < 6; f++)
        order[f]: [
          for (int i = 0; i < 9; i++)
            CubeColorUtils.fromNotation(scramble[f * 9 + i]),
        ],
    };

    final provider = ScannerProvider();
    for (final face in scanSequence) {
      final samples = [for (final c in truth[face]!) _lit(c, 0.55, 0.38, 0.2)];
      await provider.saveFace(
        samples.map(StickerClassifier.classify).toList(),
        samples: samples,
      );
    }

    expect(provider.scannedFaces, truth);
    expect(provider.validationResult?.errorMessage, isNull);
  });

  test('a wrong center reading is locked to the face without a warning', () async {
    final provider = ScannerProvider();
    await provider.saveFace(List.filled(9, CubeColor.yellow));

    expect(provider.scannedFaces[CubeColor.white]![4], CubeColor.white);
    expect(provider.centerMismatchError, isNull);
  });
}
