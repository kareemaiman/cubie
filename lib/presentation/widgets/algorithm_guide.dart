import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/cube_algorithm.dart';
import '../../domain/models/cube_color.dart';
import 'move_text.dart';

/// The written walk-through of an algorithm: set up, recognise, turn, check.
class AlgorithmGuide extends StatelessWidget {
  final CubeAlgorithm algorithm;
  final Map<CubeColor, CubeColor> colors;

  const AlgorithmGuide({Key? key, required this.algorithm, required this.colors}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final top = (colors[CubeColor.white] ?? CubeColor.white).name;
    final front = (colors[CubeColor.green] ?? CubeColor.green).name;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading('1. Hold the cube'),
          _body('${top[0].toUpperCase()}${top.substring(1)} on top, $front facing you. Do not turn the whole cube until you finish.'),
          _heading('2. Check you have this case'),
          _body(algorithm.recognitionPattern),
          _heading('3. Do the turns'),
          for (var i = 0; i < algorithm.moves.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 34,
                    child: Text(
                      algorithm.moves[i],
                      style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(child: _body(MoveText.describe(algorithm.moves[i], colors))),
                ],
              ),
            ),
          _heading('4. What you should get'),
          _body(algorithm.description),
          _heading('Finger tricks'),
          _body(algorithm.fingerTricksTips),
        ],
      ),
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
      );

  Widget _body(String text) => Text(text, style: const TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.35));
}
