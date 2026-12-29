import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/logger.dart';
import '../../data/database/database_helper.dart';
import '../../domain/models/cube_color.dart';
import '../../vision/color/sticker_classifier.dart';
import '../../vision/grid/reading_smoother.dart';
import '../../vision/grid/scan_grid_geometry.dart';
import '../../vision/hsv/yuv_color_sampler.dart';
import '../state/scanner_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/camera_overlay_grid.dart';
import '../widgets/manual_color_picker_dialog.dart';
import '../widgets/scanner_bottom_controls.dart';
import '../widgets/scanner_prompt_banner.dart';
import 'solution_viewer_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Guided 6-Face Camera Scanner Screen with Live Hardware Camera Feed
class CameraScannerScreen extends StatefulWidget {
  const CameraScannerScreen({Key? key}) : super(key: key);

  @override
  State<CameraScannerScreen> createState() => _CameraScannerScreenState();
}

class _CameraScannerScreenState extends State<CameraScannerScreen> with WidgetsBindingObserver {
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  bool _isProcessingStream = false;
  List<CubeColor>? _liveSampledColors;
  List<List<int>>? _liveSamples;
  final ReadingSmoother _smoother = ReadingSmoother();
  CubeColor? _smoothedFace;
  Size _scanArea = Size.zero;
  String? _cameraError;
  bool _isFlashOn = false;

  bool _isPausedForNavigation = false;
  bool _isInitializingCamera = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _loadSavedColorProfile();
  }

  Future<void> _loadSavedColorProfile() async {
    try {
      final baselines = await DatabaseHelper().getActiveColorProfile();
      if (baselines != null && mounted) {
        Provider.of<ScannerProvider>(context, listen: false).setCustomBaselines(baselines);
      }
    } catch (_) {}
  }

  Future<void> _navigateWithCameraPause(Widget screen) async {
    _isPausedForNavigation = true;
    final oldController = _cameraController;
    _cameraController = null;
    if (mounted) setState(() => _isCameraInitialized = false);

    if (oldController != null) {
      try {
        if (oldController.value.isStreamingImages) {
          await oldController.stopImageStream();
        }
      } catch (_) {}
      try {
        await oldController.dispose();
      } catch (_) {}
    }

    if (mounted) {
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    }

    if (mounted) {
      // Allow hardware camera HAL to cleanly release before re-initializing
      await Future.delayed(const Duration(milliseconds: 300));
      _isPausedForNavigation = false;
      await _loadSavedColorProfile();
      await _initializeCamera();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _cameraController = null;
      cameraController.dispose();
      setState(() => _isCameraInitialized = false);
    } else if (state == AppLifecycleState.resumed && !_isPausedForNavigation) {
      _initializeCamera();
    }
  }

  Future<void> _initializeCamera() async {
    if (_isPausedForNavigation || _isInitializingCamera || !mounted) return;
    _isInitializingCamera = true;

    try {
      final cameras = await availableCameras();
      if (_isPausedForNavigation || !mounted) return;
      if (cameras.isEmpty) {
        AppLogger.warning('No camera hardware detected on device', tag: 'CameraScannerScreen');
        if (mounted) setState(() => _cameraError = "No camera hardware detected.");
        return;
      }

      final backCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.values.asNameMap()[AppConfig.getString('camera_resolution')] ?? ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await controller.initialize();
      if (_isPausedForNavigation || !mounted) {
        await controller.dispose();
        return;
      }

      _cameraController = controller;
      AppLogger.info('Camera hardware controller initialized successfully', tag: 'CameraScannerScreen');

      // Off unless switched on with the flash button
      try {
        await controller.setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
      } catch (_) {
        _isFlashOn = false;
      }

      if (_isPausedForNavigation || !mounted || _cameraController != controller) {
        return;
      }

      controller.startImageStream((CameraImage image) {
        if (_isProcessingStream || _isPausedForNavigation || _cameraController != controller) return;
        _isProcessingStream = true;

        try {
          if (_scanArea.isEmpty) return;
          final scanner = Provider.of<ScannerProvider>(context, listen: false);
          // Do not mix frames of the previous face into the next one
          if (_smoothedFace != scanner.currentTargetFace) {
            _smoothedFace = scanner.currentTargetFace;
            _smoother.clear();
          }
          final grid = ScanGridGeometry.gridInPreview(_scanArea, _previewAspect(controller));
          final samples = _smoother.add(YUVColorSampler.sampleGrid(image, grid));
          final colors = [
            for (final rgb in samples)
              StickerClassifier.classify(rgb, baselines: scanner.customBaselines),
          ];
          if (mounted && _cameraController == controller) {
            setState(() {
              _liveSamples = samples;
              _liveSampledColors = colors;
            });
          }
        } catch (e) {
          AppLogger.error('YUV Face Grid sampling failed: $e', tag: 'CameraScannerScreen');
        } finally {
          _isProcessingStream = false;
        }
      });

      if (mounted && _cameraController == controller) {
        setState(() {
          _isCameraInitialized = true;
          _cameraError = null;
        });
      }
    } catch (e) {
      AppLogger.error('Camera initialization error: $e', tag: 'CameraScannerScreen');
      if (mounted) {
        setState(() {
          _cameraError = tr('Camera access error: {error}', {'error': e});
          _isCameraInitialized = false;
        });
      }
    } finally {
      _isInitializingCamera = false;
    }
  }

  /// Width / height of the preview in portrait, where the sensor is rotated 90 degrees
  double _previewAspect(CameraController? controller) {
    if (controller == null || !controller.value.isInitialized) return 0.75;
    final size = controller.value.previewSize;
    return size != null ? size.height / size.width : 1.0 / controller.value.aspectRatio;
  }

  Future<void> _toggleFlashlight() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;
    try {
      final nextMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(nextMode);
      if (mounted) setState(() => _isFlashOn = !_isFlashOn);
    } catch (e) {
      AppLogger.warning('Could not toggle flash mode: $e', tag: 'CameraScannerScreen');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _isPausedForNavigation = true;
    final controller = _cameraController;
    _cameraController = null;
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanner = Provider.of<ScannerProvider>(context);

    // Navigate ONCE to Solution Viewer when state validation succeeds
    if (!scanner.hasNavigatedToSolution &&
        scanner.validationResult?.isValid == true &&
        scanner.solutionResult != null &&
        scanner.solutionResult!.isSolved) {
      scanner.markNavigatedToSolution();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SolutionViewerScreen(
              solution: scanner.solutionResult!,
              scannedFaces: scanner.scannedFaces,
              stdScannedFaces: scanner.getStandardBoyScannedFaces(),
              colorMap: scanner.fromStandardBoy,
            ),
          ),
        );
      });
    }

    final targetColor = scanner.currentTargetFace;

    return Scaffold(
      drawer: AppDrawer(onNavigateWithPause: _navigateWithCameraPause),
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', width: 30, height: 30),
            const SizedBox(width: 10),
            Flexible(child: Text(tr("Cubie Scanner"), overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _isFlashOn ? Colors.amberAccent : context.ink70,
            ),
            tooltip: _isFlashOn ? tr("Turn Flash Off") : tr("Turn Flash On"),
            onPressed: _toggleFlashlight,
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: tr("Edit Current Face"),
            onPressed: () {
              final currentStickers = scanner.scannedFaces[targetColor] ?? List.filled(9, targetColor);
              showDialog(
                context: context,
                builder: (_) => ManualColorPickerDialog(
                  faceColor: targetColor,
                  initialStickers: currentStickers,
                  onSaved: (edited) => scanner.updateFaceStickers(targetColor, edited),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: tr("Reset Scan"),
            onPressed: () => scanner.resetScan(),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            ScannerPromptBanner(
              targetColor: targetColor,
              adjacents: scanner.getAdjacentCenters(targetColor),
              directionLabel: scanner.getFaceDirectionLabel(targetColor),
              topCenterColor: scanner.getAdjacentCenters(targetColor)[0],
              scannedColors: scanner.scannedFaces.keys.toSet(),
              steps: scanSequence,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_isCameraInitialized && _cameraController != null)
                    ClipRect(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: _previewAspect(_cameraController),
                          child: CameraPreview(_cameraController!),
                        ),
                      ),
                    )
                  else
                    Center(
                      child: Text(
                        _cameraError ?? tr("Initializing Camera Hardware..."),
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      _scanArea = constraints.biggest;
                      return CustomPaint(
                        size: constraints.biggest,
                        painter: CameraOverlayGridPainter(
                          targetFaceColor: targetColor,
                          previewAspect: _previewAspect(_cameraController),
                          liveSampledColors: _liveSampledColors,
                        ),
                      );
                    },
                  ),
                ],
              ),
              ),
            ),
            const SizedBox(height: 8),
            ScannerBottomControls(
              scanner: scanner,
              targetColor: targetColor,
              liveSampledColors: _liveSampledColors,
              liveSamples: _liveSamples,
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
