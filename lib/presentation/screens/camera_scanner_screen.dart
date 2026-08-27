import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/logger.dart';
import '../../data/database/database_helper.dart';
import '../../domain/models/cube_color.dart';
import '../../vision/hsv/yuv_color_sampler.dart';
import '../state/scanner_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/camera_overlay_grid.dart';
import '../widgets/manual_color_picker_dialog.dart';
import '../widgets/scanner_bottom_controls.dart';
import '../widgets/scanner_prompt_banner.dart';
import 'manual_input_screen.dart';
import 'solution_viewer_screen.dart';

/// Guided 6-Face Camera Scanner Screen with Live Hardware Camera Feed & Flashlight by Default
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
  String? _cameraError;
  bool _isFlashOn = true;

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
        ResolutionPreset.medium,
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

      // Enable torch / flashlight by default for consistent illumination
      try {
        if (_cameraController == controller && controller.value.isInitialized) {
          await controller.setFlashMode(FlashMode.torch);
          _isFlashOn = true;
        }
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
          final customBaselines = Provider.of<ScannerProvider>(context, listen: false).customBaselines;
          final sampled = YUVColorSampler.sample3x3Grid(image, customBaselines: customBaselines);
          if (mounted && _cameraController == controller) {
            setState(() {
              _liveSampledColors = sampled;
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
          _cameraError = "Camera access error: $e";
          _isCameraInitialized = false;
        });
      }
    } finally {
      _isInitializingCamera = false;
    }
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
        toolbarHeight: 68,
        elevation: 2,
        titleSpacing: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', width: 26, height: 26),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                "Cubie Scanner",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E1E2C),
        actions: [
          IconButton(
            icon: Icon(
              _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: _isFlashOn ? Colors.amberAccent : Colors.white38,
            ),
            tooltip: _isFlashOn ? "Turn Flash Off" : "Turn Flash On",
            onPressed: _toggleFlashlight,
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.amber),
            tooltip: "Edit Current Face",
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
            tooltip: "Reset Scan",
            onPressed: () => scanner.resetScan(),
          ),
        ],
      ),
      backgroundColor: const Color(0xFF12121D),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            ScannerPromptBanner(
              targetColor: targetColor,
              adjacents: scanner.getAdjacentCenters(targetColor),
              directionLabel: scanner.getFaceDirectionLabel(targetColor),
              topCenterColor: scanner.getAdjacentCenters(targetColor)[0],
            ),
            if (scanner.centerMismatchError != null)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        scanner.centerMismatchError!,
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_isCameraInitialized && _cameraController != null)
                    ClipRect(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final previewSize = _cameraController!.value.previewSize;
                          // In Android portrait orientation, camera sensor dimensions are rotated 90 degrees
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
                      ),
                    )
                  else
                    Center(
                      child: Text(
                        _cameraError ?? "Initializing Camera Hardware...",
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  CustomPaint(
                    size: const Size(double.infinity, double.infinity),
                    painter: CameraOverlayGridPainter(
                      targetFaceColor: targetColor,
                      liveSampledColors: _liveSampledColors,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ScannerBottomControls(
              scanner: scanner,
              targetColor: targetColor,
              liveSampledColors: _liveSampledColors,
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
