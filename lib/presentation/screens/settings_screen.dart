import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/utils/logger.dart';
import '../../data/database/database_helper.dart';
import '../../data/database/language_preference.dart';
import '../../data/database/theme_preference.dart';
import '../../data/database/turn_speed_preference.dart';
import '../../domain/models/cube_color.dart';
import '../state/scanner_provider.dart';
import 'color_calibration_screen.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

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
        SnackBar(content: Text(tr('Active Color Profile Updated!')), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _confirmClearScrambles() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: context.surface,
        title: Text(tr('Clear Custom Scrambles?'), style: TextStyle(color: context.ink)),
        content: Text(
          tr('This will delete all saved user scrambles from SQLite. Built-in presets will remain.'),
          style: TextStyle(color: context.ink70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('CANCEL'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('DELETE ALL')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = await _dbHelper.database;
      await db.delete(DatabaseHelper.tableScrambles, where: 'is_preset = 0');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('Custom scrambles cleared.'))),
        );
      }
    }
  }

  static String _speedName(TurnSpeed speed) => switch (speed) {
        TurnSpeed.fast => 'Fast',
        TurnSpeed.normal => 'Normal',
        TurnSpeed.slow => 'Slow',
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        title: Text(tr('Settings & Preferences'), style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: context.accent))
            : ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  _buildSectionTitle(tr('COLOR CALIBRATION PROFILES')),
                  Card(
                    color: context.surface,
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
                            activeColor: context.accent,
                            title: Text(tr(name), style: TextStyle(color: context.ink, fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              isActive ? tr('Currently active profile') : tr('Tap to activate'),
                              style: TextStyle(color: isActive ? context.accent : context.ink38, fontSize: 12),
                            ),
                            onChanged: (val) {
                              if (val != null) _setActiveProfile(val);
                            },
                          );
                        }).toList(),
                        Divider(color: context.ink10),
                        ListTile(
                          leading: Icon(Icons.add_circle_outline_rounded, color: context.accent),
                          title: Text(tr('Create New Calibration Profile'), style: TextStyle(color: context.ink)),
                          trailing: Icon(Icons.arrow_forward_ios_rounded, color: context.ink38, size: 14),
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
                  _buildSectionTitle(tr('SOLVER & 3D ANIMATION')),
                  Card(
                    color: context.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        ListTile(
                          title: Text(tr('Slice Turn Animation Speed'), style: TextStyle(color: context.ink)),
                          subtitle: Text(tr(_speedName(TurnSpeedPreference.current)), style: TextStyle(color: context.accent, fontSize: 12)),
                          trailing: DropdownButton<TurnSpeed>(
                            value: TurnSpeedPreference.current,
                            dropdownColor: context.surface,
                            style: TextStyle(color: context.ink),
                            underline: const SizedBox(),
                            items: [
                              DropdownMenuItem(value: TurnSpeed.fast, child: Text(tr('Fast (180ms)'))),
                              DropdownMenuItem(value: TurnSpeed.normal, child: Text(tr('Normal (320ms)'))),
                              DropdownMenuItem(value: TurnSpeed.slow, child: Text(tr('Slow (600ms)'))),
                            ],
                            onChanged: (val) async {
                              if (val == null) return;
                              await TurnSpeedPreference.choose(val);
                              if (mounted) setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildSectionTitle(tr('DATABASE & DATA MANAGEMENT')),
                  Card(
                    color: context.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
                          title: Text(tr('Clear Custom Saved Scrambles'), style: TextStyle(color: Colors.redAccent)),
                          subtitle: Text(tr('Removes all user saved scrambles from SQLite'), style: TextStyle(color: context.ink38, fontSize: 12)),
                          onTap: _confirmClearScrambles,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildSectionTitle(tr('LANGUAGE')),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: SegmentedButton<String>(
                        segments: [
                          ButtonSegment(value: '', label: Text(tr('System'))),
                          const ButtonSegment(value: 'en', label: Text('English')),
                          const ButtonSegment(value: 'ar', label: Text('العربية')),
                        ],
                        selected: {LanguagePreference.locale.value?.languageCode ?? ''},
                        onSelectionChanged: (choice) async {
                          await LanguagePreference.choose(choice.first.isEmpty ? null : Locale(choice.first));
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildSectionTitle(tr('APPEARANCE')),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: ValueListenableBuilder<ThemeMode>(
                        valueListenable: ThemePreference.mode,
                        builder: (context, mode, _) => SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment(value: ThemeMode.system, label: Text(tr('System'))),
                            ButtonSegment(value: ThemeMode.light, label: Text(tr('Light'))),
                            ButtonSegment(value: ThemeMode.dark, label: Text(tr('Dark'))),
                          ],
                          selected: {mode},
                          onSelectionChanged: (choice) => ThemePreference.choose(choice.first),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Text(
                      tr('Cubie Solver v{version} • Two-Phase Kociemba Engine', {'version': AppConfig.getString('version')}),
                      style: TextStyle(color: context.ink24, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: TextStyle(color: context.ink54, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: Translations.spacing(1.0)),
      ),
    );
  }
}
