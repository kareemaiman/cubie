import 'package:flutter/material.dart';
import '../../domain/models/cube_color.dart';
import '../../domain/models/dynamic_face_orientor.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Manual Sticker Color Override Dialog Widget
/// Allows users to quickly customize and correct the 9 sticker colors of a single cube face.
class ManualColorPickerDialog extends StatefulWidget {
  /// The target face color being edited.
  final CubeColor faceColor;

  /// Initial list of 9 stickers.
  final List<CubeColor> initialStickers;

  /// Callback when the user confirms and saves the edited stickers.
  final ValueChanged<List<CubeColor>> onSaved;

  // Deprecated parameters kept for backwards compatibility
  final List<CubeColor>? adjacents;
  final Function(String direction, CubeColor selectedColor)? onDirectionChanged;

  const ManualColorPickerDialog({
    Key? key,
    required this.faceColor,
    required this.initialStickers,
    required this.onSaved,
    this.adjacents,
    this.onDirectionChanged,
  }) : super(key: key);

  @override
  State<ManualColorPickerDialog> createState() => _ManualColorPickerDialogState();
}

class _ManualColorPickerDialogState extends State<ManualColorPickerDialog> {
  late List<CubeColor> _stickers;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _stickers = List.from(widget.initialStickers);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Color(widget.faceColor.hexValue),
              shape: BoxShape.circle,
              border: Border.all(color: context.ink, width: 1.5),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            tr('Edit Face ({color})', {'color': tr(widget.faceColor.name.toUpperCase())}),
            style: TextStyle(color: context.ink, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tr("Tap a sticker cell, then select a color below to update it:"),
              style: TextStyle(color: context.ink70, fontSize: 13),
            ),
            const SizedBox(height: 16),
            // 3x3 Grid Matrix of Facelet Stickers
            SizedBox(
              width: 210,
              height: 210,
              child: ltr(GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: 9,
                itemBuilder: (context, index) {
                  final isSelected = index == _selectedIndex;
                  final isCenter = index == 4;
                  final color = _stickers[index];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIndex = index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(color.hexValue),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? context.accent : (isCenter ? context.ink : context.ink54),
                          width: isSelected ? 3.5 : (isCenter ? 2.5 : 1.5),
                        ),
                        boxShadow: isSelected
                            ? [BoxShadow(color: context.accent, blurRadius: 8, spreadRadius: 1)]
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          color.notation,
                          style: TextStyle(
                            color: color == CubeColor.white || color == CubeColor.yellow
                                ? Colors.black
                                : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              )),
            ),
            const SizedBox(height: 20),
            // Color Palette Picker Buttons
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: CubeColor.values.map((color) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _stickers[_selectedIndex] = color;
                      // Auto advance to next sticker index
                      _selectedIndex = (_selectedIndex + 1) % 9;
                    });
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Color(color.hexValue),
                      shape: BoxShape.circle,
                      border: Border.all(color: context.ink24, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        color.notation,
                        style: TextStyle(
                          color: color == CubeColor.white || color == CubeColor.yellow
                              ? Colors.black
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          tooltip: tr("Rotate Face 90° Clockwise"),
          icon: Icon(Icons.rotate_right, color: context.accent),
          onPressed: () {
            setState(() {
              _stickers = DynamicFaceOrientor.rotateClockwise(_stickers);
            });
          },
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr("CANCEL"), style: TextStyle(color: context.ink60)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: context.accent,
            foregroundColor: context.onAccent,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () {
            widget.onSaved(_stickers);
            Navigator.of(context).pop();
          },
          child: Text(tr("SAVE FACE"), style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
