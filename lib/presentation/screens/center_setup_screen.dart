import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/logger.dart';
import '../../domain/models/cube_color.dart';
import '../state/scanner_provider.dart';

/// Screen allowing the user to configure their 6 physical cube center colors upfront.
class CenterSetupScreen extends StatefulWidget {
  /// Optional callback invoked when centers are confirmed.
  final VoidCallback? onConfirmed;

  const CenterSetupScreen({Key? key, this.onConfirmed}) : super(key: key);

  @override
  State<CenterSetupScreen> createState() => _CenterSetupScreenState();
}

class _CenterSetupScreenState extends State<CenterSetupScreen> {
  late CubeColor _up;
  late CubeColor _down;
  late CubeColor _front;
  late CubeColor _back;
  late CubeColor _right;
  late CubeColor _left;
  String _selectedPosition = 'FRONT'; // UP, DOWN, FRONT, BACK, RIGHT, LEFT

  @override
  void initState() {
    super.initState();
    final scanner = Provider.of<ScannerProvider>(context, listen: false);
    _up = scanner.upCenter;
    _down = scanner.downCenter;
    _front = scanner.frontCenter;
    _back = scanner.backCenter;
    _right = scanner.rightCenter;
    _left = scanner.leftCenter;
  }

  void _applyStandardBoyPreset() {
    setState(() {
      _up = CubeColor.white;
      _down = CubeColor.yellow;
      _front = CubeColor.green;
      _back = CubeColor.blue;
      _right = CubeColor.red;
      _left = CubeColor.orange;
    });
  }

  void _setColorForSelectedPosition(CubeColor color) {
    setState(() {
      switch (_selectedPosition) {
        case 'UP':
          _up = color;
          break;
        case 'DOWN':
          _down = color;
          break;
        case 'FRONT':
          _front = color;
          break;
        case 'BACK':
          _back = color;
          break;
        case 'RIGHT':
          _right = color;
          break;
        case 'LEFT':
          _left = color;
          break;
      }
    });
  }

  CubeColor _getColorForPosition(String pos) {
    switch (pos) {
      case 'UP': return _up;
      case 'DOWN': return _down;
      case 'FRONT': return _front;
      case 'BACK': return _back;
      case 'RIGHT': return _right;
      case 'LEFT': return _left;
      default: return CubeColor.white;
    }
  }

  bool get _hasValidSixColors {
    final set = {_up, _down, _front, _back, _right, _left};
    return set.length == 6;
  }

  void _confirmCenters() {
    if (!_hasValidSixColors) return;

    final scanner = Provider.of<ScannerProvider>(context, listen: false);
    final success = scanner.setCenterScheme(
      up: _up,
      down: _down,
      front: _front,
      back: _back,
      right: _right,
      left: _left,
    );

    if (success) {
      AppLogger.info('Centers confirmed in CenterSetupScreen', tag: 'CenterSetupScreen');
      if (widget.onConfirmed != null) {
        widget.onConfirmed!();
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _hasValidSixColors;

    return Scaffold(
      backgroundColor: const Color(0xFF12121D),
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 2,
        backgroundColor: const Color(0xFF1E1E2C),
        title: const Text("Configure Cube Centers", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.restore, color: Colors.amber, size: 18),
            label: const Text("BOY Preset", style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
            onPressed: _applyStandardBoyPreset,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildHeaderInstructions(),
              const SizedBox(height: 16),
              _buildUnfoldedNet(),
              const SizedBox(height: 16),
              _buildColorPalettePicker(),
              const SizedBox(height: 16),
              if (!isValid) _buildDuplicateWarning(),
              const SizedBox(height: 16),
              _buildConfirmButton(isValid),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderInstructions() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: Colors.amber, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Select each face position on the cube net below and choose its center color. Once set, adjacent sides are configured automatically!",
              style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  /// Unfolded 2D Cross Net of the 6 Cube Centers
  Widget _buildUnfoldedNet() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          // Row 1: UP (Top)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [_buildCenterTile('UP', 'TOP (U)')],
          ),
          const SizedBox(height: 8),
          // Row 2: LEFT, FRONT, RIGHT, BACK
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildCenterTile('LEFT', 'LEFT (L)'),
              const SizedBox(width: 8),
              _buildCenterTile('FRONT', 'FRONT (F)'),
              const SizedBox(width: 8),
              _buildCenterTile('RIGHT', 'RIGHT (R)'),
              const SizedBox(width: 8),
              _buildCenterTile('BACK', 'BACK (B)'),
            ],
          ),
          const SizedBox(height: 8),
          // Row 3: DOWN (Bottom)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [_buildCenterTile('DOWN', 'BOTTOM (D)')],
          ),
        ],
      ),
    );
  }

  Widget _buildCenterTile(String positionKey, String label) {
    final isSelected = _selectedPosition == positionKey;
    final color = _getColorForPosition(positionKey);

    return GestureDetector(
      onTap: () => setState(() => _selectedPosition = positionKey),
      child: Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          color: Color(color.hexValue),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.amberAccent : Colors.white60,
            width: isSelected ? 3.5 : 1.5,
          ),
          boxShadow: isSelected
              ? [const BoxShadow(color: Colors.amberAccent, blurRadius: 8, spreadRadius: 1)]
              : [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 4)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              color.name[0].toUpperCase(),
              style: TextStyle(
                color: color == CubeColor.white || color == CubeColor.yellow ? Colors.black : Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color == CubeColor.white || color == CubeColor.yellow ? Colors.black87 : Colors.white70,
                fontSize: 8.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPalettePicker() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          Text(
            "Assign color for: $_selectedPosition",
            style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: CubeColor.values.map((c) {
              final isCurrent = _getColorForPosition(_selectedPosition) == c;
              return GestureDetector(
                onTap: () => _setColorForSelectedPosition(c),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Color(c.hexValue),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isCurrent ? Colors.amberAccent : Colors.white,
                      width: isCurrent ? 3 : 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 4),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      c.name[0].toUpperCase(),
                      style: TextStyle(
                        color: c == CubeColor.white || c == CubeColor.yellow ? Colors.black : Colors.white,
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
    );
  }

  Widget _buildDuplicateWarning() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.redAccent),
      ),
      child: const Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Each of the 6 face centers must have a unique color.",
              style: TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(bool isValid) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isValid ? Colors.amber : Colors.grey.shade800,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: isValid ? _confirmCenters : null,
        child: const Text(
          "SAVE & CONTINUE TO SCANNER",
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
