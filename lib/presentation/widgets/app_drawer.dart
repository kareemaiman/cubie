import 'package:flutter/material.dart';
import '../screens/algorithm_library_screen.dart';
import '../screens/center_setup_screen.dart';
import '../screens/color_calibration_screen.dart';
import '../screens/learn_solve_screen.dart';
import '../screens/manual_input_screen.dart';
import '../screens/onboarding_tutorial_screen.dart';
import '../screens/settings_screen.dart';
import 'saved_scrambles_modal.dart';
import '../../core/theme/app_theme.dart';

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
      backgroundColor: AppTheme.background,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _buildHeader(),
          _buildSectionHeader('SCANNING & CUBE SETUP'),
          _buildTile(
            icon: Icons.grid_view_rounded,
            color: const Color(0xFF00E676),
            title: 'Manual Input Grid',
            subtitle: 'Direct 54-facelet sticker editor',
            onTap: () => _navigate(context, const ManualInputScreen()),
          ),
          _buildTile(
            icon: Icons.colorize_rounded,
            color: Colors.cyanAccent,
            title: 'Color Calibration',
            subtitle: '6-color baseline reticle wizard',
            onTap: () => _navigate(context, const ColorCalibrationScreen()),
          ),
          _buildTile(
            icon: Icons.tune_rounded,
            color: AppTheme.accent,
            title: 'Configure Cube Centers',
            subtitle: 'Set custom physical color scheme',
            onTap: () => _navigate(context, const CenterSetupScreen()),
          ),
          const Divider(color: Colors.white10, height: 24),
          _buildSectionHeader('PERSISTENCE & PRESETS'),
          _buildTile(
            icon: Icons.bookmark_rounded,
            color: Colors.pinkAccent,
            title: 'Saved Scrambles & Presets',
            subtitle: 'Superflip, Checkerboard & custom states',
            onTap: () {
              Navigator.of(context).pop();
              SavedScramblesModal.show(context);
            },
          ),
          const Divider(color: Colors.white10, height: 24),
          _buildSectionHeader('LEARNING & ALGORITHMS'),
          _buildTile(
            icon: Icons.school_rounded,
            color: AppTheme.success,
            title: 'Learn to Solve',
            subtitle: 'Your cube, stage by stage',
            onTap: () => _navigate(context, const LearnSolveScreen()),
          ),
          _buildTile(
            icon: Icons.menu_book_rounded,
            color: AppTheme.accent,
            title: 'Algorithm Library',
            subtitle: '3-tier CFOP & interactive 3D visualizer',
            onTap: () => _navigate(context, const AlgorithmLibraryScreen()),
          ),
          _buildTile(
            icon: Icons.help_outline_rounded,
            color: Colors.orangeAccent,
            title: 'User Guide & Tutorial',
            subtitle: 'Scanning tips and solving rules',
            onTap: () => _navigate(context, const OnboardingTutorialScreen()),
          ),
          const Divider(color: Colors.white10, height: 24),
          _buildSectionHeader('PREFERENCES'),
          _buildTile(
            icon: Icons.settings_rounded,
            color: Colors.white70,
            title: 'Settings',
            subtitle: 'Color profiles, defaults & SQLite data',
            onTap: () => _navigate(context, const SettingsScreen()),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      color: AppTheme.surface,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image(image: AssetImage('assets/images/logo.png'), width: 44, height: 44),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cubie Solver Pro',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 6),
          Text(
            'Computer Vision & Kociemba 3D Solver',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white38,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTile({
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
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 11)),
      onTap: onTap,
    );
  }
}
