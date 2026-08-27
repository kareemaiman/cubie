import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/logger.dart';
import '../../data/database/database_helper.dart';
import '../../domain/models/cube_color.dart';
import '../state/scanner_provider.dart';
import 'color_calibration_screen.dart';

/// Settings and Customization Screen
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _profiles = [];
  String? _activeProfileId;
  bool _isLoading = true;
  bool _defaultTorch = true;
  String _animationSpeed = "Normal";

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final profiles = await _dbHelper.getAllColorProfiles();
      final active = profiles.firstWhere((p) => (p['is_active'] as int) == 1, orElse: () => profiles.first);
      setState(() {
        _profiles = profiles;
        _activeProfileId = active['id'] as String;
        _isLoading = false;
      });
    } catch (e) {
      AppLogger.warning('Failed to load settings: $e', tag: 'SettingsScreen');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _setActiveProfile(String profileId) async {
    final db = await _dbHelper.database;
    await db.update(DatabaseHelper.tableColorProfiles, {'is_active': 0});
    await db.update(
      DatabaseHelper.tableColorProfiles,
      {'is_active': 1},
      where: 'id = ?',
      whereArgs: [profileId],
    );

    final baselines = await _dbHelper.getActiveColorProfile();
    if (baselines != null && mounted) {
      Provider.of<ScannerProvider>(context, listen: false).setCustomBaselines(baselines);
    }

    await _loadSettings();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Active Color Profile Updated!'), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _confirmClearScrambles() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text('Clear Custom Scrambles?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will delete all saved user scrambles from SQLite. Built-in presets will remain.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('DELETE ALL'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = await _dbHelper.database;
      await db.delete(DatabaseHelper.tableScrambles, where: 'is_preset = 0');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Custom scrambles cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF12121D),
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: const Text('Settings & Preferences', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E1E2C),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                _buildSectionTitle('COLOR CALIBRATION PROFILES'),
                Card(
                  color: const Color(0xFF1E1E2C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      ..._profiles.map((p) {
                        final id = p['id'] as String;
                        final name = p['profile_name'] as String;
                        final isActive = id == _activeProfileId;
                        return RadioListTile<String>(
                          value: id,
                          groupValue: _activeProfileId,
                          activeColor: const Color(0xFF6C63FF),
                          title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            isActive ? 'Currently active profile' : 'Tap to activate',
                            style: TextStyle(color: isActive ? Colors.cyanAccent : Colors.white38, fontSize: 12),
                          ),
                          onChanged: (val) {
                            if (val != null) _setActiveProfile(val);
                          },
                        );
                      }).toList(),
                      const Divider(color: Colors.white10),
                      ListTile(
                        leading: const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF6C63FF)),
                        title: const Text('Create New Calibration Profile', style: TextStyle(color: Colors.white)),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 14),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ColorCalibrationScreen()),
                          );
                          await _loadSettings();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _buildSectionTitle('CAMERA & VISION DEFAULTS'),
                Card(
                  color: const Color(0xFF1E1E2C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: _defaultTorch,
                        activeColor: const Color(0xFF6C63FF),
                        title: const Text('Flashlight on Startup', style: TextStyle(color: Colors.white)),
                        subtitle: const Text('Provides uniform lighting for camera color detection', style: TextStyle(color: Colors.white38, fontSize: 12)),
                        onChanged: (val) => setState(() => _defaultTorch = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _buildSectionTitle('SOLVER & 3D ANIMATION'),
                Card(
                  color: const Color(0xFF1E1E2C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Slice Turn Animation Speed', style: TextStyle(color: Colors.white)),
                        subtitle: Text(_animationSpeed, style: const TextStyle(color: Colors.cyanAccent, fontSize: 12)),
                        trailing: DropdownButton<String>(
                          value: _animationSpeed,
                          dropdownColor: const Color(0xFF1E1E2C),
                          style: const TextStyle(color: Colors.white),
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(value: 'Fast', child: Text('Fast (180ms)')),
                            DropdownMenuItem(value: 'Normal', child: Text('Normal (320ms)')),
                            DropdownMenuItem(value: 'Slow', child: Text('Slow (600ms)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _animationSpeed = val);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _buildSectionTitle('DATABASE & DATA MANAGEMENT'),
                Card(
                  color: const Color(0xFF1E1E2C),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                        title: const Text('Clear Custom Saved Scrambles', style: TextStyle(color: Colors.redAccent)),
                        subtitle: const Text('Removes all user saved scrambles from SQLite', style: TextStyle(color: Colors.white38, fontSize: 12)),
                        onTap: _confirmClearScrambles,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'Cubie Solver v0.3.0 • Two-Phase Kociemba Engine',
                    style: TextStyle(color: Colors.white24, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0),
      ),
    );
  }
}
