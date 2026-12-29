import 'package:flutter/material.dart';
import '../screens/algorithm_library_screen.dart';
import '../screens/center_setup_screen.dart';
import '../screens/color_calibration_screen.dart';
import '../screens/learn_solve_screen.dart';
import '../screens/manual_input_screen.dart';
import '../screens/onboarding_tutorial_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/timer_screen.dart';
import 'saved_scrambles_modal.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Navigation Drawer organizing application features and tools
class AppDrawer extends StatelessWidget {
  final Future<void> Function(Widget screen)? onNavigateWithPause;

  const AppDrawer({
    Key? key,
    this.onNavigateWithPause,
  }) : super(key: key);

  void _navigate(BuildContext context, Widget screen) {
    Navigator.of(context).pop(); // Close drawer
    if (onNavigateWithPause != null) {
      onNavigateWithPause!(screen);
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: context.bg,
      child: ListView(
        // Keeps the last entry above the phone's navigation buttons
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        children: [
          _buildHeader(context),
          _buildSectionHeader(context, tr('SCANNING & CUBE SETUP')),
          _buildTile(context, 
            icon: Icons.grid_view_rounded,
            color: context.success,
            title: tr('Manual Input Grid'),
            subtitle: tr('Direct 54-facelet sticker editor'),
            onTap: () => _navigate(context, const ManualInputScreen()),
          ),
          _buildTile(context, 
            icon: Icons.colorize_rounded,
            color: context.accent,
            title: tr('Color Calibration'),
            subtitle: tr('6-color baseline reticle wizard'),
            onTap: () => _navigate(context, const ColorCalibrationScreen()),
          ),
          _buildTile(context, 
            icon: Icons.tune_rounded,
            color: context.accent,
            title: tr('Configure Cube Centers'),
            subtitle: tr('Set custom physical color scheme'),
            onTap: () => _navigate(context, const CenterSetupScreen()),
          ),
          Divider(color: context.ink10, height: 24),
          _buildSectionHeader(context, tr('PERSISTENCE & PRESETS')),
          _buildTile(context, 
            icon: Icons.bookmark_rounded,
            color: Colors.pinkAccent,
            title: tr('Saved Scrambles & Presets'),
            subtitle: tr('Superflip, Checkerboard & custom states'),
            onTap: () {
              Navigator.of(context).pop();
              SavedScramblesModal.show(context);
            },
          ),
          Divider(color: context.ink10, height: 24),
          _buildSectionHeader(context, tr('LEARNING & ALGORITHMS')),
          _buildTile(context, 
            icon: Icons.timer_rounded,
            color: Colors.teal,
            title: tr('Speedcubing Timer'),
            subtitle: tr('Scrambles, inspection & records'),
            onTap: () => _navigate(context, const TimerScreen()),
          ),
          _buildTile(context, 
            icon: Icons.school_rounded,
            color: context.success,
            title: tr('Learn to Solve'),
            subtitle: tr('Your cube, stage by stage'),
            onTap: () => _navigate(context, const LearnSolveScreen()),
          ),
          _buildTile(context, 
            icon: Icons.menu_book_rounded,
            color: context.accent,
            title: tr('Algorithm Library'),
            subtitle: tr('3-tier CFOP & interactive 3D visualizer'),
            onTap: () => _navigate(context, const AlgorithmLibraryScreen()),
          ),
          _buildTile(context, 
            icon: Icons.help_outline_rounded,
            color: Colors.orangeAccent,
            title: tr('User Guide & Tutorial'),
            subtitle: tr('Scanning tips and solving rules'),
            onTap: () => _navigate(context, const OnboardingTutorialScreen()),
          ),
          Divider(color: context.ink10, height: 24),
          _buildSectionHeader(context, tr('PREFERENCES')),
          _buildTile(context, 
            icon: Icons.settings_rounded,
            color: context.ink70,
            title: tr('Settings'),
            subtitle: tr('Color profiles, defaults & SQLite data'),
            onTap: () => _navigate(context, const SettingsScreen()),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      color: context.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image(image: AssetImage('assets/images/logo.png'), width: 44, height: 44),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr('Cubie Solver Pro'),
                  style: TextStyle(color: context.ink, fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            tr('Computer Vision & Kociemba 3D Solver'),
            style: TextStyle(color: context.ink70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Text(
        title,
        style: TextStyle(
          color: context.ink38,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: Translations.spacing(1.2),
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: TextStyle(color: context.ink, fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: TextStyle(color: context.ink38, fontSize: 11)),
      onTap: onTap,
    );
  }
}
