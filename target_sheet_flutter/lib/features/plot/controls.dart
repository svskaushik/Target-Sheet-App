import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/repositories/settings_repository.dart';
import '../../state/session.dart';
import '../../ui/choice_row.dart';
import '../../ui/value_stepper.dart';
import 'shot_menu.dart';
import 'sight_text.dart';
import 'wind_dialog.dart';

const zoneChoices = [
  Choice('V', 'V'),
  Choice('5', '5'),
  Choice('4', '4'),
  Choice('3', '3'),
  Choice('2', '2'),
  Choice('1', '1'),
  Choice('M', 'M', semanticLabel: 'Miss'),
];

const callChoices = [
  Choice(ShotCall.good, '✓', semanticLabel: 'Good'),
  Choice(ShotCall.high, '↑', semanticLabel: 'High'),
  Choice(ShotCall.low, '↓', semanticLabel: 'Low'),
  Choice(ShotCall.left, '←', semanticLabel: 'Left'),
  Choice(ShotCall.right, '→', semanticLabel: 'Right'),
  Choice(ShotCall.bad, '✕', semanticLabel: 'Bad'),
];

/// The choices of which sighters count, named after the sighters.
List<Choice<Conversion>> conversionChoices(Series s) => [
  for (final option in conversionOptions(s))
    Choice(option, switch (option) {
      Conversion.none => 'None',
      Conversion.last => s.convertibleSighters == 2 ? 'B' : 'A',
      Conversion.both => 'A+B',
    }),
];

/// Value and call of one shot, then the sights.
class PlotControls extends ConsumerStatefulWidget {
  const PlotControls({
    super.key,
    required this.series,
    required this.openShot,
    required this.settings,
  });

  final Series series;
  final Shot? openShot;
  final AppSettings settings;

  @override
  ConsumerState<PlotControls> createState() => _PlotControlsState();
}

class _PlotControlsState extends ConsumerState<PlotControls> {
  bool _showMean = false;

  SeriesSession get _session => ref.read(seriesSessionProvider.notifier);

  /// The latest, since a held button steps before this widget is rebuilt.
  Series get _series => ref.read(seriesSessionProvider).value!;

  /// Sets one or both settings of the open shot, or else of the next shot.
  void _setSight({double? Function()? wind, double? Function()? elev}) {
    final s = _series;
    final id = widget.openShot?.id;
    if (id == null) {
      _session.setSight(
        wind: wind == null ? s.currentWindMoa : wind(),
        elev: elev == null ? s.currentElevMoa : elev(),
      );
    } else {
      final shot = s.shots.firstWhere((x) => x.id == id);
      _session.updateShot(shot.copyWith(windMoa: wind, elevMoa: elev));
    }
  }

  /// One click; a setting that is not set counts from 0.
  void _step(int direction, {required bool wind}) {
    final s = _series;
    final id = widget.openShot?.id;
    final shot = id == null ? null : s.shots.firstWhere((x) => x.id == id);
    final now = wind
        ? (shot == null ? s.currentWindMoa : shot.windMoa)
        : (shot == null ? s.currentElevMoa : shot.elevMoa);
    final next = stepByClicks(now, direction, s.clicksPerMoa);
    wind ? _setSight(wind: () => next) : _setSight(elev: () => next);
  }

  void _typeElev(String typed) {
    final value = parseElev(typed);
    if (value == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Type elevation as 11.25.')));
    } else {
      _setSight(elev: () => value);
    }
  }

  Future<void> _typeWind(double? current) async {
    final value = await showWindDialog(context, current);
    if (value != null && mounted) _setSight(wind: () => value);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.series;
    final open = widget.openShot;
    final shot = open ?? s.shots.lastOrNull;
    final title = Theme.of(context).textTheme.titleMedium;
    final openLabel = open == null
        ? null
        : shotLabels(s)[s.shots.indexWhere((x) => x.id == open.id)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shot != null) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'Shot ${shotLabels(s)[s.shots.indexOf(shot)]}',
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
          ChoiceRow<String>(
            key: const ValueKey('values'),
            choices: zoneChoices,
            selected: shot.signalledZone ?? shot.computedZone,
            onSelected: (zone) =>
                _session.updateShot(shot.copyWith(signalledZone: () => zone)),
          ),
          Text('Call', style: title),
          ChoiceRow<ShotCall>(
            key: const ValueKey('calls'),
            choices: callChoices,
            selected: shot.call,
            // Tapping the call again clears it.
            onSelected: (call) => _session.updateShot(
              withCall(shot, call == shot.call ? null : call),
            ),
          ),
          const Divider(),
        ],
        ConversionLine(series: s),
        if (openLabel != null)
          Text('Shot $openLabel was fired on', style: title),
        ValueStepper(
          key: ValueKey('elev-${open?.id}'),
          label: 'Elev',
          text: elevText(open == null ? s.currentElevMoa : open.elevMoa),
          onDecrement: () => _step(-1, wind: false),
          onIncrement: () => _step(1, wind: false),
          onSubmitted: _typeElev,
        ),
        ValueStepper(
          key: ValueKey('wind-${open?.id}'),
          label: 'Wind',
          text: windText(open == null ? s.currentWindMoa : open.windMoa),
          onDecrement: () => _step(-1, wind: true),
          onIncrement: () => _step(1, wind: true),
          // Wind has a side, so it is asked for in its own box.
          onSubmitted: (_) {},
          onEdit: () =>
              _typeWind(open == null ? s.currentWindMoa : open.windMoa),
        ),
        if (open == null) ?_suggestion(),
      ],
    );
  }

  /// Live series in progress only, and never in quiet mode (02 §6.1).
  Widget? _suggestion() {
    final s = widget.series;
    final settings = widget.settings;
    final elev = settings.suggestElevation, wind = settings.suggestWind;
    if (settings.quietMode ||
        s.entryMode != EntryMode.live ||
        s.status != SeriesStatus.inProgress ||
        !(elev || wind)) {
      return null;
    }
    final suggested = suggestedSetting(s);
    if (suggested == null) return null;
    final text = [
      'Suggested',
      if (elev) 'el ${elevText(suggested.elev)}',
      if (wind) 'wind ${windText(suggested.wind)}',
      '(${suggested.shots})',
    ].join(' ');
    final mean = [
      '· mean',
      if (elev) 'el ${suggested.rawElev.toStringAsFixed(2)}',
      if (wind)
        'wind ${suggested.rawWind.abs().toStringAsFixed(2)}'
            '${suggested.rawWind < 0 ? 'L' : 'R'}',
    ].join(' ');
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(
          onPressed: () => setState(() => _showMean = !_showMean),
          child: Text(_showMean ? '$text $mean' : text),
        ),
        OutlinedButton(
          onPressed: () => _setSight(
            wind: wind ? () => suggested.wind : null,
            elev: elev ? () => suggested.elev : null,
          ),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

/// Shown while the choice is open and there is more than one.
class ConversionLine extends ConsumerWidget {
  const ConversionLine({super.key, required this.series});

  final Series series;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (series.conversion != null || conversionOptions(series).length < 2) {
      return const SizedBox.shrink();
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text('Convert:', style: Theme.of(context).textTheme.titleMedium),
        ChoiceRow<Conversion>(
          choices: conversionChoices(series),
          selected: series.conversion,
          onSelected: ref.read(seriesSessionProvider.notifier).setConversion,
        ),
      ],
    );
  }
}
