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
import '../shot_table.dart';
import '../sight_text.dart';
import '../wind_dialog.dart';

/// The row being filled in: the open one, or else the last if a touch has
/// placed it and no value is signalled yet. Null is the blank row, which is
/// also where an armed extra sighter goes.
Shot? _currentRow(Series s, String? openShotId, {required bool extra}) {
  final open = s.shots.where((x) => x.id == openShotId).firstOrNull;
  if (open != null) return open;
  if (extra) return null;
  final last = s.shots.lastOrNull;
  return last?.xMm != null && last?.signalledZone == null ? last : null;
}

class QuickTable extends ConsumerStatefulWidget {
  const QuickTable({
    super.key,
    required this.openShotId,
    required this.onOpenShot,
    required this.extraArmed,
    required this.onExtraLogged,
    required this.child,
  });

  /// The row a touch on the target gives a position to.
  final String? openShotId;
  final ValueChanged<String?> onOpenShot;

  /// The next shot logged is an extra sighter.
  final bool extraArmed;
  final VoidCallback onExtraLogged;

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
    final row = _currentRow(s, widget.openShotId, extra: widget.extraArmed);
    if (row == null) {
      final extra = widget.extraArmed;
      if (_session.logValue(zone, extraSighter: extra) == null) {
        _say('Series complete. Add an extra sighter or tap Done.');
      }
      if (extra) widget.onExtraLogged();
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
    final row = _currentRow(s, widget.openShotId, extra: widget.extraArmed);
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
    final row = _currentRow(s, widget.openShotId, extra: widget.extraArmed);
    final now = wind
        ? (row == null ? s.currentWindMoa : row.windMoa)
        : (row == null ? s.currentElevMoa : row.elevMoa);
    final next = (now ?? 0) + direction / s.clicksPerMoa;
    wind ? _setSight(wind: () => next) : _setSight(elev: () => next);
  }

  void _typeElev(String typed) {
    final value = parseElev(typed);
    if (value == null) {
      _say('Type elevation as 11.25.');
    } else {
      _setSight(elev: () => value);
    }
  }

  Future<void> _typeWind(double? current) async {
    final value = await showWindDialog(context, current);
    if (value != null && mounted) _setSight(wind: () => value);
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
    final kind = widget.extraArmed ? ShotKind.extraSighter : nextShotKind(s);
    final nextLabel = kind == null ? null : nextShotLabel(s, kind);
    final row = _currentRow(s, widget.openShotId, extra: widget.extraArmed);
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
          onSubmitted: _typeElev,
        ),
        ValueStepper(
          key: ValueKey('wind-${widget.openShotId}'),
          label: 'Wind',
          text: windText(row == null ? s.currentWindMoa : row.windMoa),
          onDecrement: () => _step(-1, wind: true),
          onIncrement: () => _step(1, wind: true),
          onSubmitted: (_) {},
          onEdit: () => _typeWind(row == null ? s.currentWindMoa : row.windMoa),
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
            choices: callChoices,
            selected: shot.call,
            // Tapping the call again clears it.
            onSelected: (call) => _session.updateShot(
              withCall(shot, call == shot.call ? null : call),
            ),
          ),
        ],
        const Divider(),
        ShotTable(
          series: s,
          currentId: row?.id,
          nextLabel: nextLabel,
          onShot: (id) =>
              widget.onOpenShot(id == widget.openShotId ? null : id),
          onNext: () => widget.onOpenShot(null),
        ),
      ],
    );
  }
}
