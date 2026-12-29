/// Every shot as on a paper sheet: `Shot · Value · Elev · Wind · Call`, then
/// the next one.
library;

import 'package:flutter/material.dart';
import 'package:targetsheet_core/core.dart';

import 'controls.dart';
import 'sight_text.dart';

/// The label the next shot of [kind] will get.
String nextShotLabel(Series s, ShotKind kind) {
  final next = Shot(
    id: '',
    createdAt: s.createdAt,
    updatedAt: s.updatedAt,
    seriesId: s.id,
    seq: s.shots.length,
    kind: kind,
  );
  return shotLabels(s.copyWith(shots: [...s.shots, next])).last;
}

class ShotTable extends StatelessWidget {
  const ShotTable({
    super.key,
    required this.series,
    required this.currentId,
    required this.nextLabel,
    required this.onShot,
    required this.onNext,
  });

  final Series series;

  /// The highlighted shot; null highlights the next one.
  final String? currentId;

  /// Null when the series is complete.
  final String? nextLabel;

  final ValueChanged<String> onShot;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final labels = shotLabels(series);
    // What each would be called unconverted: a sighter's letter.
    final letters = shotLabels(series.copyWith(conversion: () => null));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Cells(['Shot', 'Value', 'Elev', 'Wind', 'Call']),
        for (final (i, e) in series.shots.indexed)
          _line(
            context,
            key: ValueKey('row-$i'),
            current: e.id == currentId,
            onTap: () => onShot(e.id),
            cells: [
              e.kind == ShotKind.sighter && labels[i] != letters[i]
                  ? '${labels[i]} (${letters[i]})'
                  : labels[i],
              e.signalledZone ?? e.computedZone ?? '–',
              elevText(e.elevMoa) ?? '–',
              windText(e.windMoa) ?? '–',
              callChoices.where((c) => c.value == e.call).firstOrNull?.label ??
                  '',
            ],
          ),
        if (nextLabel case final label?)
          _line(
            context,
            key: const ValueKey('row-next'),
            current: currentId == null,
            onTap: onNext,
            cells: [
              label,
              '–',
              elevText(series.currentElevMoa) ?? '–',
              windText(series.currentWindMoa) ?? '–',
              '',
            ],
          ),
      ],
    );
  }

  Widget _line(
    BuildContext context, {
    required Key key,
    required bool current,
    required VoidCallback onTap,
    required List<String> cells,
  }) => MergeSemantics(
    key: key,
    child: Semantics(
      button: true,
      selected: current,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          alignment: Alignment.center,
          // An outline as well as the fill: never colour alone.
          decoration: current
              ? BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                    width: 2,
                  ),
                )
              : null,
          child: _Cells(cells),
        ),
      ),
    ),
  );
}

/// One line of the table, in equal columns.
class _Cells extends StatelessWidget {
  const _Cells(this.texts);

  final List<String> texts;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final text in texts)
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ),
    ],
  );
}
