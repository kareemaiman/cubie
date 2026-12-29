import 'package:flutter/material.dart';
import '../../core/utils/logger.dart';
import '../../data/database/app_flags.dart';
import '../screens/camera_scanner_screen.dart';
import '../screens/onboarding_tutorial_screen.dart';

/// Shows the tutorial before the scanner the first time the app is opened.
class FirstRunGate extends StatefulWidget {
  const FirstRunGate({Key? key}) : super(key: key);

  @override
  State<FirstRunGate> createState() => _FirstRunGateState();
}

class _FirstRunGateState extends State<FirstRunGate> {
  bool? _showTutorial;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var seen = true;
    try {
      seen = await AppFlags.isSet(AppFlags.tutorialSeen);
    } catch (e) {
      // Never keep someone from the scanner over a tutorial
      AppLogger.warning('Could not read first-run flag: $e', tag: 'FirstRunGate');
    }
    if (mounted) setState(() => _showTutorial = !seen);
  }

  void _finish() {
    AppFlags.set(AppFlags.tutorialSeen);
    setState(() => _showTutorial = false);
  }

  @override
  Widget build(BuildContext context) {
    // The scanner is built only afterwards, so the camera stays off until then
    return switch (_showTutorial) {
      null => const Scaffold(),
      true => OnboardingTutorialScreen(onComplete: _finish),
      false => const CameraScannerScreen(),
    };
  }
}
