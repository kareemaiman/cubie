import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Confirmation shown once all six colors have been calibrated
class CalibrationCompleteDialog extends StatelessWidget {
  final VoidCallback onStartScanning;

  const CalibrationCompleteDialog({Key? key, required this.onStartScanning}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Color(0xFF00E676)),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "Calibration Complete!",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: const Text(
        "Your custom color profile has been saved to SQLite and applied. "
        "You only need to calibrate once for this cube!",
        style: TextStyle(color: Colors.white70, fontSize: 13),
      ),
      actions: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: onStartScanning,
          child: const Text("START SCANNING", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
