import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../../state/providers.dart';
import '../../../state/save_queue.dart';
import '../../../ui/choice_row.dart';
import 'wind_clock.dart';

const _lights = {
  Light.bright: 'Bright',
  Light.dull: 'Dull',
  Light.changing: 'Changing',
};
const _weather = {
  Weather.hot: 'Hot',
  Weather.warm: 'Warm',
  Weather.cool: 'Cool',
  Weather.cold: 'Cold',
  Weather.rain: 'Rain',
};
const _mirages = {
  Mirage.none: 'None',
  Mirage.slowLeft: 'Slow left',
  Mirage.slowRight: 'Slow right',
  Mirage.fastLeft: 'Fast left',
  Mirage.fastRight: 'Fast right',
  Mirage.boiling: 'Boiling',
};

/// docs/spec/04-ux.md section 9. Everything is optional; a second tap on a
/// choice clears it.
class ConditionsSheet extends ConsumerStatefulWidget {
  const ConditionsSheet({
    super.key,
    required this.seriesId,
    required this.initial,
    required this.onChanged,
  });

  final String seriesId;
  final Conditions initial;
  final ValueChanged<Conditions> onChanged;

  @override
  ConsumerState<ConditionsSheet> createState() => _ConditionsSheetState();
}

class _ConditionsSheetState extends ConsumerState<ConditionsSheet> {
  late var _conditions = widget.initial;
  late final _temperature = TextEditingController(text: _degrees(_conditions));
  late final _notes = TextEditingController(text: _conditions.notes);
  var _badTemperature = false;
  Conditions? _last;

  @override
  void initState() {
    super.initState();
    _loadLast();
  }

  @override
  void dispose() {
    _temperature.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// What the newest other finished series recorded, if anything.
  Future<void> _loadLast() async {
    final repository = ref.read(seriesRepositoryProvider);
    await ref.read(saveStateProvider.notifier).settle();
    final finished = await repository.watchFinished().first;
    final json = finished
        .where((s) => s.id != widget.seriesId)
        .firstOrNull
        ?.conditionsJson;
    if (json == null || !mounted) return;
    final last = Conditions.fromJson(jsonDecode(json) as Map<String, Object?>);
    if (last != Conditions()) setState(() => _last = last);
  }

  static String _degrees(Conditions c) {
    final t = c.tempC;
    if (t == null) return '';
    return t == t.roundToDouble() ? '${t.round()}' : '$t';
  }

  void _set(Conditions next) {
    setState(() => _conditions = next);
    widget.onChanged(next);
  }

  void _sameAsLast() {
    final next = Conditions.fromJson({
      ..._conditions.unknown,
      ..._last!.toJson(),
    });
    _temperature.text = _degrees(next);
    _notes.text = next.notes ?? '';
    _badTemperature = false;
    _set(next);
  }

  void _setTemperature(String text) {
    final typed = text.trim().replaceAll(',', '.');
    final value = double.tryParse(typed);
    _badTemperature = typed.isNotEmpty && value == null;
    _set(_conditions.copyWith(tempC: () => value));
  }

  void _toggleWeather(Weather tapped) => _set(
    _conditions.copyWith(
      weather: [
        for (final w in Weather.values)
          if (_conditions.weather.contains(w) != (w == tapped)) w,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme;
    final c = _conditions;

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 4),
      child: Text(text, style: titles.titleMedium),
    );
    Widget row<T>(
      String key,
      Map<T, String> labels,
      T? selected,
      void Function(T?) onSelected,
    ) => ChoiceRow<T>(
      key: ValueKey(key),
      choices: [for (final e in labels.entries) Choice(e.key, e.value)],
      selected: selected,
      onSelected: (v) => onSelected(v == selected ? null : v),
    );

    return Padding(
      key: const ValueKey('conditions-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Conditions', style: titles.titleLarge),
              TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(minimumSize: const Size(56, 56)),
                child: const Text('Done'),
              ),
            ],
          ),
          OutlinedButton(
            key: const ValueKey('same-as-last'),
            onPressed: _last == null ? null : _sameAsLast,
            style: OutlinedButton.styleFrom(minimumSize: const Size(56, 56)),
            child: const Text('Same as last series'),
          ),
          heading('Wind from'),
          WindClock(
            selected: c.windFrom,
            onSelected: (h) =>
                _set(c.copyWith(windFrom: () => h == c.windFrom ? null : h)),
          ),
          heading('Flag'),
          row(
            'flag',
            {for (var n = 0; n <= 5; n++) n: '$n'},
            c.flag,
            (v) => _set(c.copyWith(flag: () => v)),
          ),
          heading('Light'),
          row(
            'light',
            _lights,
            c.light,
            (v) => _set(c.copyWith(light: () => v)),
          ),
          heading('Weather'),
          Wrap(
            key: const ValueKey('weather'),
            spacing: 2,
            children: [
              for (final e in _weather.entries)
                _Toggle(
                  label: e.value,
                  selected: c.weather.contains(e.key),
                  onPressed: () => _toggleWeather(e.key),
                ),
            ],
          ),
          heading('Mirage'),
          row(
            'mirage',
            _mirages,
            c.mirage,
            (v) => _set(c.copyWith(mirage: () => v)),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('temperature'),
            controller: _temperature,
            stylusHandwritingEnabled: false,
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]')),
            ],
            decoration: InputDecoration(
              labelText: 'Temperature (°C)',
              errorText: _badTemperature ? 'Enter a number' : null,
            ),
            onChanged: _setTemperature,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('notes'),
            controller: _notes,
            maxLines: null,
            decoration: const InputDecoration(labelText: 'Notes'),
            onChanged: (text) => _set(
              _conditions.copyWith(
                notes: () => text.trim().isEmpty ? null : text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Looks like a [ChoiceRow] choice; weather allows several at once.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, 56)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
    );
    return MergeSemantics(
      child: Semantics(
        selected: selected,
        child: selected
            ? FilledButton(
                onPressed: onPressed,
                style: style,
                child: Text(label),
              )
            : OutlinedButton(
                onPressed: onPressed,
                style: style,
                child: Text(label),
              ),
      ),
    );
  }
}
