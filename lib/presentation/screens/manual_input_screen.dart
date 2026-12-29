import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/models/cube_color.dart';
import '../state/scanner_provider.dart';
import '../widgets/manual_color_picker_dialog.dart';
import '../widgets/saved_scrambles_modal.dart';
import 'algorithm_library_screen.dart';
import 'center_setup_screen.dart';
import 'onboarding_tutorial_screen.dart';
import 'solution_viewer_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Full 6-Face Manual Matrix Entry & Color Editor Screen
class ManualInputScreen extends StatelessWidget {
  const ManualInputScreen({Key? key}) : super(key: key);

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

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/logo.png', width: 28, height: 28),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                tr("Cubie Matrix"),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.bookmark_rounded, color: context.accent),
            tooltip: tr("Saved Scrambles & Presets"),
            onPressed: () => SavedScramblesModal.show(context),
          ),
          IconButton(
            icon: Icon(Icons.tune_rounded, color: context.accent),
            tooltip: tr("Configure Cube Centers"),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CenterSetupScreen()),
              );
            },
          ),
        ],
      ),
      backgroundColor: context.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(12.0),
              child: Text(
                tr("Tap any face to manually edit its 9 sticker colors:"),
                style: TextStyle(color: context.ink70, fontSize: 14),
              ),
            ),
            // 6 Faces Grid View
            Expanded(
              child: ltr(GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.9,
                ),
                itemCount: scanSequence.length,
                itemBuilder: (context, index) {
                  final faceColor = scanSequence[index];
                  final stickers = scanner.scannedFaces[faceColor] ?? List.filled(9, faceColor);

                  return GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => ManualColorPickerDialog(
                          faceColor: faceColor,
                          initialStickers: stickers,
                          onSaved: (edited) => scanner.updateFaceStickers(faceColor, edited),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Color(faceColor.hexValue), width: 2),
                      ),
                      child: Column(
                        children: [
                          Text(
                            tr('Face {n}: {color}', {'n': index + 1, 'color': tr(faceColor.name.toUpperCase())}),
                            style: TextStyle(color: context.ink, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 4,
                                mainAxisSpacing: 4,
                              ),
                              itemCount: 9,
                              itemBuilder: (context, sIdx) {
                                final color = stickers[sIdx];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Color(color.hexValue),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.black26),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              )),
            ),
            // Validation Error Banner if invalid
            if (scanner.validationResult != null && !scanner.validationResult!.isValid)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  scanner.validationResult!.errorMessage ?? tr("Invalid cube matrix"),
                  style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                ),
              ),
            // Solver Error Banner if solver search failed
            if (scanner.solutionResult != null && !scanner.solutionResult!.isSolved)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.2),
                  border: Border.all(color: Colors.orange),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  scanner.solutionResult!.error ?? tr("Pathfinding solver exceeded step limit"),
                  style: TextStyle(color: context.ink, fontSize: 13),
                ),
              ),
            // Solve Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.accent,
                    foregroundColor: context.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    // Ensure all 6 faces are populated in scannedFaces map
                    for (final color in scanSequence) {
                      if (!scanner.scannedFaces.containsKey(color)) {
                        scanner.updateFaceStickers(color, List.filled(9, color));
                      }
                    }
                    await scanner.triggerSolve();
                  },
                  child: Text(
                    tr("VALIDATE & SOLVE CUBE"),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
