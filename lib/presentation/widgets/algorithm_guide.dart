import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/cube_algorithm.dart';
import '../../domain/models/cube_color.dart';
import 'move_text.dart';
import '../../core/i18n/translations.dart';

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
      decoration: BoxDecoration(color: context.surface, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(context, tr('1. Hold the cube')),
          _body(context, tr('{top} on top, {front} facing you. Do not turn the whole cube until you finish.', {
              'top': Translations.isArabic ? tr(top) : '${top[0].toUpperCase()}${top.substring(1)}',
              'front': tr(front),
            })),
          _heading(context, tr('2. Check you have this case')),
          _body(context, tr(algorithm.recognitionPattern)),
          _heading(context, tr('3. Do the turns')),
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
                      textDirection: TextDirection.ltr,
                      textAlign: Translations.isArabic ? TextAlign.right : TextAlign.left,
                      style: TextStyle(color: context.accent, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(child: _body(context, MoveText.describe(algorithm.moves[i], colors))),
                ],
              ),
            ),
          _heading(context, tr('4. What you should get')),
          _body(context, tr(algorithm.description)),
          _heading(context, tr('Finger tricks')),
          _body(context, tr(algorithm.fingerTricksTips)),
        ],
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Text(text, style: TextStyle(color: context.ink, fontWeight: FontWeight.w700, fontSize: 13)),
      );

  Widget _body(BuildContext context, String text) => Text(text, style: TextStyle(color: context.ink70, fontSize: 12.5, height: 1.35));
}
