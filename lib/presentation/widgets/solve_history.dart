import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/solve_time.dart';
import '../../core/i18n/translations.dart';

/// Past solves, newest first. Tap one to add a penalty or delete it.
class SolveHistory extends StatelessWidget {
  final List<SolveTime> solves;
  final void Function(SolveTime, Penalty) onPenalty;
  final void Function(SolveTime) onDelete;
  final VoidCallback onClear;

  const SolveHistory({
    Key? key,
    required this.solves,
    required this.onPenalty,
    required this.onDelete,
    required this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (solves.isEmpty) {
      return Center(child: Text(tr('Your times will appear here.'), style: TextStyle(color: context.ink38)));
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: solves.length + 1,
      itemBuilder: (context, i) {
        if (i == solves.length) {
          return TextButton(onPressed: () => _confirmClear(context), child: Text(tr('Clear all times')));
        }
        final solve = solves[i];
        return ListTile(
          dense: true,
          leading: Text('${solves.length - i}', style: TextStyle(color: context.ink38)),
          title: Text(solve.label, style: TextStyle(color: context.ink, fontSize: 15, fontWeight: FontWeight.w700)),
          subtitle: Text(
            solve.scramble,
            textDirection: TextDirection.ltr,
            textAlign: Translations.isArabic ? TextAlign.right : TextAlign.left,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.ink38, fontSize: 11),
          ),
          // A solve still being saved has no id and cannot be changed yet
          onTap: solve.id == null ? null : () => _options(context, solve),
        );
      },
    );
  }

  void _options(BuildContext context, SolveTime solve) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) {
        Widget option(String text, VoidCallback action) => ListTile(
              title: Text(text),
              onTap: () {
                Navigator.pop(sheet);
                action();
              },
            );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text('${solve.label}\n${solve.scramble}', textAlign: TextAlign.center),
              ),
              option(tr('No penalty'), () => onPenalty(solve, Penalty.none)),
              option(tr('+2 seconds'), () => onPenalty(solve, Penalty.plusTwo)),
              option(tr('Did not finish (DNF)'), () => onPenalty(solve, Penalty.dnf)),
              option(tr('Delete'), () => onDelete(solve)),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: context.surface,
        title: Text(tr('Clear all times?')),
        content: Text(tr('This removes every saved solve and record.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(tr('Cancel'))),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(tr('Clear'))),
        ],
      ),
    );
    if (yes == true) onClear();
  }
}
