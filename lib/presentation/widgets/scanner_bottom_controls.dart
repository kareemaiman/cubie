import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';
import '../screens/manual_input_screen.dart';
import '../state/scanner_provider.dart';
import '../../core/i18n/translations.dart';

/// Reusable bottom action bar for camera scanner (Manual Input + Capture Face)
class ScannerBottomControls extends StatelessWidget {
  final ScannerProvider scanner;
  final CubeColor targetColor;
  final List<CubeColor>? liveSampledColors;

  /// Camera RGB readings behind [liveSampledColors]
  final List<List<int>>? liveSamples;

  const ScannerBottomControls({
    Key? key,
    required this.scanner,
    required this.targetColor,
    this.liveSampledColors,
    this.liveSamples,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.grid_view_rounded, size: 18),
              label: Text(tr("MANUAL INPUT"), maxLines: 1, overflow: TextOverflow.ellipsis),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ManualInputScreen()),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(targetColor.hexValue),
                foregroundColor: targetColor == CubeColor.yellow || targetColor == CubeColor.white
                    ? Colors.black
                    : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: const Icon(Icons.camera_alt, size: 20),
              label: Text(
                scanner.scannedFaces.containsKey(targetColor)
                    ? tr("NEXT FACE")
                    : (scanner.currentStepIndex == 5 ? tr("COMPLETE & SOLVE") : tr("CAPTURE FACE")),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                if (scanner.scannedFaces.containsKey(targetColor)) {
                  scanner.advanceStep();
                } else {
                  final colorsToSave = liveSampledColors ?? List.filled(9, targetColor);
                  scanner.saveFace(colorsToSave, samples: liveSamples);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
