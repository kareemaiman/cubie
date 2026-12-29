import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Confirmation shown once all six colors have been calibrated
class CalibrationCompleteDialog extends StatelessWidget {
  final VoidCallback onStartScanning;

  const CalibrationCompleteDialog({Key? key, required this.onStartScanning}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: context.success),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              tr("Calibration Complete!"),
              style: TextStyle(color: context.ink, fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: Text(
        tr("Your custom color profile has been saved to SQLite and applied. You only need to calibrate once for this cube!"),
        style: TextStyle(color: context.ink70, fontSize: 13),
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: context.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: onStartScanning,
          child: Text(tr("START SCANNING"), style: TextStyle(color: context.onAccent, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
