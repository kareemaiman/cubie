import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/database/database_helper.dart';
import '../../domain/models/cube_color.dart';
import '../../domain/models/saved_scramble.dart';
import '../state/scanner_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Modal dialog for Saving, Loading, and Managing persistent SQLite Cube States & Presets
class SavedScramblesModal extends StatefulWidget {
  const SavedScramblesModal({Key? key}) : super(key: key);

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SavedScramblesModal(),
    );
  }

  @override
  State<SavedScramblesModal> createState() => _SavedScramblesModalState();
}

class _SavedScramblesModalState extends State<SavedScramblesModal> {
  static const _singmasterFaceOrder = [
    CubeColor.white, // U
    CubeColor.red, // R
    CubeColor.green, // F
    CubeColor.yellow, // D
    CubeColor.orange, // L
    CubeColor.blue, // B
  ];

  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<SavedScramble> _scrambles = [];
  bool _isLoading = true;
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadScrambles();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadScrambles() async {
    setState(() => _isLoading = true);
    final list = await _dbHelper.getAllScrambles();
    setState(() {
      _scrambles = list;
      _isLoading = false;
    });
  }

  Future<void> _saveCurrentCube(ScannerProvider scanner) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final id = "scramble_${DateTime.now().millisecondsSinceEpoch}";
    final faces = scanner.scannedFaces;
    final centers = {
      'U': scanner.upCenter,
      'D': scanner.downCenter,
      'F': scanner.frontCenter,
      'B': scanner.backCenter,
      'R': scanner.rightCenter,
      'L': scanner.leftCenter,
    };

    final saved = SavedScramble(
      id: id,
      name: name,
      createdAt: DateTime.now(),
      scannedFaces: faces,
      centerScheme: centers,
      singmasterString: [
        for (final face in _singmasterFaceOrder)
          ...scanner.getStandardBoyScannedFaces()[face]!,
      ].map((color) => color.notation).join(),
      isPreset: false,
    );

    await _dbHelper.saveScramble(saved);
    _nameController.clear();
    await _loadScrambles();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr("Saved '{name}' to SQLite database!", {'name': name}), style: TextStyle(color: context.onAccent)),
          backgroundColor: context.success,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _loadIntoScanner(SavedScramble scramble, ScannerProvider scanner) {
    // Drop camera readings from any scan in progress
    scanner.resetScan();

    // 1. Set Center Scheme
    scanner.setCenterScheme(
      up: scramble.centerScheme['U'] ?? CubeColor.white,
      down: scramble.centerScheme['D'] ?? CubeColor.yellow,
      front: scramble.centerScheme['F'] ?? CubeColor.green,
      back: scramble.centerScheme['B'] ?? CubeColor.blue,
      right: scramble.centerScheme['R'] ?? CubeColor.red,
      left: scramble.centerScheme['L'] ?? CubeColor.orange,
    );

    // 2. Update Face Stickers
    for (final entry in scramble.scannedFaces.entries) {
      scanner.updateFaceStickers(entry.key, entry.value);
    }

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr("Loaded '{name}' into active cube!", {'name': tr(scramble.name)}), style: TextStyle(color: context.onAccent)),
        backgroundColor: context.accent,
      ),
    );
  }

  Future<void> _deleteScramble(String id) async {
    await _dbHelper.deleteScramble(id);
    await _loadScrambles();
  }

  @override
  Widget build(BuildContext context) {
    final scanner = Provider.of<ScannerProvider>(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Header Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: context.ink10)),
              ),
              child: Row(
                children: [
                  Icon(Icons.bookmark_rounded, color: context.accent, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      tr("Saved Cube States & Presets"),
                      style: TextStyle(color: context.ink, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: context.ink54),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Save Current Scramble Input Row
            Container(
              padding: const EdgeInsets.all(14),
              color: context.surface,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      style: TextStyle(color: context.ink, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: tr("Save current cube name (e.g. Scramble #1)..."),
                        hintStyle: TextStyle(color: context.ink38, fontSize: 12),
                        filled: true,
                        fillColor: context.surfaceHigh,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.success,
                      foregroundColor: context.onAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    icon: const Icon(Icons.save_rounded, size: 16),
                    label: Text(tr("SAVE"), style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => _saveCurrentCube(scanner),
                  ),
                ],
              ),
            ),

            // Scrambles & Presets List
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: context.accent))
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _scrambles.length,
                      itemBuilder: (context, idx) {
                        final item = _scrambles[idx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: context.surfaceHigh,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: item.isPreset ? context.accent.withOpacity(0.4) : context.ink12,
                            ),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: item.isPreset ? context.accent.withOpacity(0.2) : context.accent.withOpacity(0.2),
                              child: Icon(
                                item.isPreset ? Icons.auto_awesome_rounded : Icons.view_in_ar_rounded,
                                color: item.isPreset ? context.accent : context.accent,
                                size: 20,
                              ),
                            ),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    tr(item.name),
                                    style: TextStyle(color: context.ink, fontWeight: FontWeight.bold, fontSize: 14),
                                  ),
                                ),
                                if (item.isPreset)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: context.accent.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      tr("PRESET"),
                                      style: TextStyle(color: context.accent, fontSize: 9, fontWeight: FontWeight.w900),
                                    ),
                                  ),
                              ],
                            ),
                            subtitle: Text(
                              item.isPreset ? tr("Famous Rubik's Cube benchmark scramble") : tr('Saved on {date}', {'date': '${item.createdAt.month}/${item.createdAt.day} ${item.createdAt.hour}:${item.createdAt.minute.toString().padLeft(2, '0')}'}),
                              style: TextStyle(color: context.ink54, fontSize: 11),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.file_download_rounded, color: context.success),
                                  tooltip: tr("Load into Scanner"),
                                  onPressed: () => _loadIntoScanner(item, scanner),
                                ),
                                if (!item.isPreset)
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 20),
                                    tooltip: tr("Delete Scramble"),
                                    onPressed: () => _deleteScramble(item.id),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
