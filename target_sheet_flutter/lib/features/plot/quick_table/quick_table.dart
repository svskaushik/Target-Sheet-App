/// The lower part of a past shoot (04 §6): large value keys and the sights for
/// one row, then every shot as on a paper sheet.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../../state/session.dart';
import '../../../ui/choice_row.dart';
import '../../../ui/value_stepper.dart';
import '../controls.dart';
import '../shot_menu.dart';
import '../sight_text.dart';

const _calls = [
  Choice(ShotCall.good, '✓', semanticLabel: 'Good'),
  Choice(ShotCall.high, '↑', semanticLabel: 'High'),
  Choice(ShotCall.low, '↓', semanticLabel: 'Low'),
  Choice(ShotCall.left, '←', semanticLabel: 'Left'),
  Choice(ShotCall.right, '→', semanticLabel: 'Right'),
  Choice(ShotCall.bad, '✕', semanticLabel: 'Bad'),
];

/// The row being filled in: the open one, or else the last if a touch has
/// placed it and no value is signalled yet. Null is the blank row.
Shot? _currentRow(Series s, String? openShotId) {
  final open = s.shots.where((x) => x.id == openShotId).firstOrNull;
  if (open != null) return open;
  final last = s.shots.lastOrNull;
  return last?.xMm != null && last?.signalledZone == null ? last : null;
}

class QuickTable extends ConsumerStatefulWidget {
  const QuickTable({
    super.key,
    required this.openShotId,
    required this.onOpenShot,
    required this.child,
  });

  /// The row a touch on the target gives a position to.
  final String? openShotId;
  final ValueChanged<String?> onOpenShot;

  /// The live controls, which the table takes the place of.
  final Widget child;

  @override
  ConsumerState<QuickTable> createState() => _QuickTableState();
}

class _QuickTableState extends ConsumerState<QuickTable> {
  SeriesSession get _session => ref.read(seriesSessionProvider.notifier);

  /// The latest, since a held button steps before this widget is rebuilt.
  Series get _series => ref.read(seriesSessionProvider).value!;

  void _value(String zone) {
    final s = _series;
    final row = _currentRow(s, widget.openShotId);
    if (row == null) {
      if (_session.logValue(zone) == null) {
        _say('Series complete. Add an extra sighter or tap Done.');
      }
      return;
    }
    _session.updateShot(row.copyWith(signalledZone: () => zone));
    if (row.id == widget.openShotId) {
      final after = s.shots.indexWhere((x) => x.id == row.id) + 1;
      widget.onOpenShot(after < s.shots.length ? s.shots[after].id : null);
    }
  }

  /// Sets one setting of the current row. The last row, like the blank one,
  /// also sets what the next row repeats.
  void _setSight({double? Function()? wind, double? Function()? elev}) {
    final s = _series;
    final row = _currentRow(s, widget.openShotId);
    if (row != null) {
      _session.updateShot(row.copyWith(windMoa: wind, elevMoa: elev));
      if (row.id != s.shots.last.id) return;
    }
    _session.setSight(
      wind: wind == null ? s.currentWindMoa : wind(),
      elev: elev == null ? s.currentElevMoa : elev(),
    );
  }

  /// One click; a setting that is not set counts from 0.
  void _step(int direction, {required bool wind}) {
    final s = _series;
    final row = _currentRow(s, widget.openShotId);
    final now = wind
        ? (row == null ? s.currentWindMoa : row.windMoa)
        : (row == null ? s.currentElevMoa : row.elevMoa);
    final next = (now ?? 0) + direction / s.clicksPerMoa;
    wind ? _setSight(wind: () => next) : _setSight(elev: () => next);
  }

  void _type(String typed, {required bool wind}) {
    final value = wind ? parseWind(typed) : parseElev(typed);
    if (value == null) {
      _say(wind ? 'Type wind as 2.5L or 2.5R.' : 'Type elevation as 11.25.');
    } else {
      wind ? _setSight(wind: () => value) : _setSight(elev: () => value);
    }
  }

  void _say(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    // The plot screen rebuilds this when the series changes.
    final s = ref.watch(seriesSessionProvider).value!;
    final title = Theme.of(context).textTheme.titleMedium;
    final labels = shotLabels(s);
    final nextLabel = _nextLabel(s);
    final row = _currentRow(s, widget.openShotId);
    // The call and the menu follow the value, which has already moved on.
    final shot = row ?? s.shots.lastOrNull;
    final label = row == null ? nextLabel : labels[s.shots.indexOf(row)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label == null ? 'Series complete' : 'Shot $label', style: title),
        ChoiceRow<String>(
          key: const ValueKey('values'),
          choices: zoneChoices,
          selected: row?.signalledZone ?? row?.computedZone,
          onSelected: _value,
        ),
        ConversionLine(series: s),
        ValueStepper(
          key: ValueKey('elev-${widget.openShotId}'),
          label: 'Elev',
          text: elevText(row == null ? s.currentElevMoa : row.elevMoa),
          onDecrement: () => _step(-1, wind: false),
          onIncrement: () => _step(1, wind: false),
          onSubmitted: (typed) => _type(typed, wind: false),
        ),
        ValueStepper(
          key: ValueKey('wind-${widget.openShotId}'),
          label: 'Wind',
          text: windText(row == null ? s.currentWindMoa : row.windMoa),
          keyboardType: TextInputType.text,
          onDecrement: () => _step(-1, wind: true),
          onIncrement: () => _step(1, wind: true),
          onSubmitted: (typed) => _type(typed, wind: true),
        ),
        if (shot != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'Call, shot ${labels[s.shots.indexOf(shot)]}',
                  style: title,
                ),
              ),
              IconButton(
                tooltip: 'Shot menu',
                style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
                onPressed: () => showShotMenu(context, shot.id),
                icon: const Icon(Icons.more_horiz),
              ),
            ],
          ),
          ChoiceRow<ShotCall>(
            key: const ValueKey('calls'),
            choices: _calls,
            selected: shot.call,
            // Tapping the call again clears it.
            onSelected: (call) => _session.updateShot(
              withCall(shot, call == shot.call ? null : call),
            ),
          ),
        ],
        const Divider(),
        const _Cells(['Shot', 'Value', 'Elev', 'Wind', 'Call']),
        for (final (i, e) in s.shots.indexed)
          _line(
            key: ValueKey('row-$i'),
            current: e.id == row?.id,
            onTap: () =>
                widget.onOpenShot(e.id == widget.openShotId ? null : e.id),
            cells: [
              labels[i],
              e.signalledZone ?? e.computedZone ?? '–',
              elevText(e.elevMoa) ?? '–',
              windText(e.windMoa) ?? '–',
              _calls.where((c) => c.value == e.call).firstOrNull?.label ?? '',
            ],
          ),
        if (nextLabel != null)
          _line(
            key: const ValueKey('row-next'),
            current: row == null,
            onTap: () => widget.onOpenShot(null),
            cells: [
              nextLabel,
              '–',
              elevText(s.currentElevMoa) ?? '–',
              windText(s.currentWindMoa) ?? '–',
              '',
            ],
          ),
      ],
    );
  }

  Widget _line({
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

  /// The label the next shot will get, or null when the series is complete.
  String? _nextLabel(Series s) {
    final kind = nextShotKind(s);
    if (kind == null) return null;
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
