import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';
import '../screens/manual_input_screen.dart';
import '../state/scanner_provider.dart';

/// Reusable bottom action bar for camera scanner (Manual Input + Capture Face)
class ScannerBottomControls extends StatelessWidget {
  final ScannerProvider scanner;
  final CubeColor targetColor;
  final List<CubeColor>? liveSampledColors;

  const ScannerBottomControls({
    Key? key,
    required this.scanner,
    required this.targetColor,
    this.liveSampledColors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                side: const BorderSide(color: Colors.white24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.grid_view_rounded, size: 18),
              label: const Text("MANUAL INPUT"),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ManualInputScreen()),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(targetColor.hexValue),
                foregroundColor: targetColor == CubeColor.yellow || targetColor == CubeColor.white
                    ? Colors.black
                    : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.camera_alt, size: 20),
              label: Text(
                scanner.scannedFaces.containsKey(targetColor)
                    ? "NEXT FACE"
                    : (scanner.currentStepIndex == 5 ? "COMPLETE & SOLVE" : "CAPTURE FACE"),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                if (scanner.scannedFaces.containsKey(targetColor)) {
                  scanner.advanceStep();
                } else {
                  final colorsToSave = liveSampledColors ?? List.filled(9, targetColor);
                  scanner.saveFace(colorsToSave);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
