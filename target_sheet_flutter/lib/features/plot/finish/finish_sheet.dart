import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../../state/session.dart';
import '../../../ui/choice_row.dart';
import '../../../ui/score_text.dart';
import '../controls.dart';
import 'save_elevation.dart';

/// Pops true for Finish (04 §5.5).
class FinishSheet extends ConsumerStatefulWidget {
  const FinishSheet({
    super.key,
    required this.targetNumber,
    required this.notes,
    required this.onTargetNumber,
    required this.onNotes,
  });

  /// As they were when the sheet opened.
  final String targetNumber, notes;
  final ValueChanged<String> onTargetNumber, onNotes;

  @override
  ConsumerState<FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends ConsumerState<FinishSheet> {
  /// Kept on show after choosing, so that the choice can be changed.
  late final _askConversion =
      ref.read(seriesSessionProvider).value?.conversion == null;

  @override
  Widget build(BuildContext context) {
    final series = ref.watch(seriesSessionProvider).value;
    if (series == null) return const SizedBox.shrink();
    final total = totalOf(series);
    final group = groupStats(series, GroupView.sightChangesRemoved);
    final missing = total.fired < series.countingShots;
    void finish() => Navigator.pop(context, true);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ScoreText(
            points: total.points,
            v: total.v,
            fired: total.fired,
            of: series.countingShots,
          ),
          Text('V count ${total.v}'),
          Text(
            'Group, sight changes removed: '
            '${group == null ? '–' : '${group.extremeSpreadMoa.toStringAsFixed(2)} MOA'}',
          ),
          SaveElevation(series: series),
          if (_askConversion && conversionOptions(series).length > 1)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                const Text('Convert:'),
                ChoiceRow<Conversion>(
                  choices: conversionChoices(series),
                  selected: series.conversion,
                  onSelected: ref
                      .read(seriesSessionProvider.notifier)
                      .setConversion,
                ),
              ],
            ),
          TextFormField(
            initialValue: widget.targetNumber,
            onChanged: widget.onTargetNumber,
            // A stylus would otherwise write, with no keyboard.
            stylusHandwritingEnabled: false,
            decoration: const InputDecoration(labelText: 'Target number'),
          ),
          TextFormField(
            initialValue: widget.notes,
            onChanged: widget.onNotes,
            maxLines: null,
            decoration: const InputDecoration(labelText: 'Notes'),
          ),
          if (missing) ...[
            Text(
              '${total.fired} of ${series.countingShots} shots logged. '
              'Finish anyway?',
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep shooting'),
            ),
            TextButton(onPressed: finish, child: const Text('Finish')),
          ] else
            FilledButton(onPressed: finish, child: const Text('Finish')),
        ],
      ),
    );
  }
}
