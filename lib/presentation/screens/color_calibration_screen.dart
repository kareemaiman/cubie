import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/logger.dart';
import '../../data/database/database_helper.dart';
import '../../domain/models/cube_color.dart';
import '../../vision/hsv/yuv_color_sampler.dart';
import '../state/scanner_provider.dart';
import '../widgets/calibration_complete_dialog.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// 6-Color Baseline Calibration Screen
/// Guides the user through scanning a single sticker of each color to calibrate
/// lighting-independent baseline profiles saved persistently in SQLite.
class ColorCalibrationScreen extends StatefulWidget {
  /// Replaces the camera as the source of readings, for tests
  final List<int>? Function()? readSticker;

  const ColorCalibrationScreen({Key? key, this.readSticker}) : super(key: key);

  @override
  State<ColorCalibrationScreen> createState() => _ColorCalibrationScreenState();
}

class _ColorCalibrationScreenState extends State<ColorCalibrationScreen> {
  static const List<CubeColor> _calibrationOrder = [
    CubeColor.white,
    CubeColor.yellow,
    CubeColor.red,
    CubeColor.green,
    CubeColor.orange,
    CubeColor.blue,
  ];

  CameraController? _cameraController;
  bool _isCameraReady = false;
  int _currentStep = 0; // 0 to 5
  final Map<CubeColor, List<int>> _calibratedRGB = {};
  bool _isFlashOn = false;
  List<int>? _latestReading;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) return;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;

      final controller = CameraController(
        cameras.firstWhere(
          (cam) => cam.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.values.asNameMap()[AppConfig.getString('camera_resolution')] ?? ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await controller.initialize();
      // Off unless switched on with the flash button
      try {
        await controller.setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
      } catch (_) {
        _isFlashOn = false;
      }

      // The middle cell of a centered grid lies under the on-screen reticle
      await controller.startImageStream((image) {
        _latestReading = YUVColorSampler.sampleGrid(image, const Rect.fromLTWH(0.35, 0.35, 0.3, 0.3))[4];
      });

      if (mounted) {
        setState(() {
          _cameraController = controller;
          _isCameraReady = true;
        });
      }
    } catch (e) {
      AppLogger.warning('Camera init for calibration failed: $e', tag: 'ColorCalibration');
    }
  }

  Future<void> _cleanlyCloseCamera() async {
    final controller = _cameraController;
    _cameraController = null;
    if (controller != null) {
      try {
        if (controller.value.isInitialized) {
          await controller.setFlashMode(FlashMode.off);
        }
      } catch (_) {}
      try {
        await controller.dispose();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    final controller = _cameraController;
    _cameraController = null;
    controller?.dispose();
    super.dispose();
  }

  Future<void> _toggleFlashlight() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    try {
      final nextMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(nextMode);
      if (mounted) setState(() => _isFlashOn = !_isFlashOn);
    } catch (e) {
      AppLogger.warning('Could not toggle flash mode: $e', tag: 'ColorCalibration');
    }
  }

  Future<void> _sampleCurrentColor() async {
    final currentColor = _calibrationOrder[_currentStep];

    final sampleRGB = widget.readSticker != null ? widget.readSticker!() : _latestReading;
    if (sampleRGB == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr("The camera is not ready yet. Try again."))),
      );
      return;
    }

    setState(() {
      _calibratedRGB[currentColor] = sampleRGB;
    });

    if (_currentStep < _calibrationOrder.length - 1) {
      setState(() => _currentStep++);
    } else {
      await _saveCalibrationProfile();
    }
  }

  Future<void> _saveCalibrationProfile() async {
    final scanner = Provider.of<ScannerProvider>(context, listen: false);
    final dbHelper = DatabaseHelper();

    try {
      await dbHelper.saveColorProfile(
        id: 'user_calibrated_profile',
        profileName: 'Calibrated Physical Cube',
        baselines: _calibratedRGB,
      );
    } catch (e, stack) {
      AppLogger.error('Error saving color profile: $e', tag: 'ColorCalibrationScreen', error: e, stackTrace: stack);
    }

    scanner.setCustomBaselines(_calibratedRGB);

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => CalibrationCompleteDialog(
          onStartScanning: () async {
            Navigator.of(context).pop(); // Close dialog
            await _cleanlyCloseCamera();
            if (mounted) {
              Navigator.of(context).pop(); // Return to scanner
            }
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _calibrationOrder[_currentStep];
    final colorName = tr(currentColor.name.toUpperCase());

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: Text(
          tr("Cube Color Calibration"),
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            await _cleanlyCloseCamera();
            if (mounted) Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _isFlashOn ? Colors.amberAccent : context.ink54,
            ),
            tooltip: _isFlashOn ? tr("Turn Flash Off") : tr("Turn Flash On"),
            onPressed: _toggleFlashlight,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Progress Step Pill Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: context.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.ink12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: context.accent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      tr('STEP {n}/6', {'n': _currentStep + 1}),
                      style: TextStyle(color: context.onAccent, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      tr('Target: {color} Sticker', {'color': colorName}),
                      style: TextStyle(color: context.ink, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Viewfinder with Reticle
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: context.ink24),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_isCameraReady && _cameraController != null)
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final previewSize = _cameraController!.value.previewSize;
                          final double portraitRatio = previewSize != null
                              ? previewSize.height / previewSize.width
                              : (1.0 / _cameraController!.value.aspectRatio);

                          return Center(
                            child: AspectRatio(
                              aspectRatio: portraitRatio,
                              child: CameraPreview(_cameraController!),
                            ),
                          );
                        },
                      )
                    else
                      Center(
                        child: Icon(Icons.videocam_outlined, size: 48, color: context.ink24),
                      ),

                    // Target Reticle Box
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Color(currentColor.hexValue),
                          width: 3.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Color(currentColor.hexValue).withOpacity(0.4),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),

                    Positioned(
                      bottom: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tr('Align center box over 1 {color} square', {'color': colorName}),
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Color Swatches Scanned So Far
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _calibrationOrder.map((c) {
                  final isScanned = _calibratedRGB.containsKey(c);
                  final isCurrent = c == currentColor;
                  return Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: Color(c.hexValue),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isCurrent ? context.ink : (isScanned ? context.success : Colors.transparent),
                            width: isCurrent ? 3.0 : 1.5,
                          ),
                        ),
                        child: isScanned
                            ? const Center(child: Icon(Icons.check, size: 18, color: Colors.black))
                            : null,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        c.name.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          color: isCurrent ? context.ink : context.ink38,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Calibrate Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(currentColor.hexValue),
                    foregroundColor: currentColor == CubeColor.yellow || currentColor == CubeColor.white ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.colorize_rounded),
                  label: Text(
                    tr('CALIBRATE {color}', {'color': colorName}),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: Translations.spacing(0.5)),
                  ),
                  onPressed: _sampleCurrentColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
