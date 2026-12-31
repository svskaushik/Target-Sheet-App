/// The new series sheet, which also enters a past shoot (04 §4).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../ui/choice_row.dart';
import '../../ui/value_stepper.dart';
import 'shoot_providers.dart';

const _usualShots = [7, 10, 15, 20];

const _bodies = {
  RuleBody.nraUk: 'NRA UK',
  RuleBody.icfra: 'ICFRA / NRAA',
  RuleBody.dcra: 'DCRA',
};

/// Pops the [SeriesSetup] on Start.
class SeriesSheet extends ConsumerStatefulWidget {
  const SeriesSheet({super.key, required this.initial});

  /// A past shoot is one with a date.
  final SeriesSetup initial;

  @override
  ConsumerState<SeriesSheet> createState() => _SeriesSheetState();
}

class _SeriesSheetState extends ConsumerState<SeriesSheet> {
  late var _body = widget.initial.body;
  late var _unit = widget.initial.unit;
  late var _distance = widget.initial.distance;
  late var _shots = widget.initial.countingShots;
  late var _other = !_usualShots.contains(_shots);
  late var _sighters = widget.initial.sighters;
  late var _rifleId = widget.initial.rifleId ?? '';
  late var _ammunitionId = widget.initial.ammunitionId ?? '';
  late var _system = widget.initial.system;
  late var _shotAt = widget.initial.shotAt;

  List<TargetFace> get _faces => currentFaces(body: _body, unit: _unit);

  void _setBody(RuleBody body) => setState(() {
    _body = body;
    if (currentFaces(body: body, unit: _unit).isEmpty) {
      _unit = DistanceUnit.yd;
      _distance = null;
    }
    if (!_faces.any((f) => f.distance.value == _distance)) _distance = null;
  });

  void _setUnit(DistanceUnit unit) => setState(() {
    // The same number in the other unit is a different distance.
    if (unit != _unit) _distance = null;
    _unit = unit;
  });

  void _setShots(int shots) => setState(() => _shots = shots.clamp(1, 50));

  Future<void> _pickDate() async {
    final local = _shotAt!.toLocal();
    final date = await showDatePicker(
      context: context,
      initialDate: local,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(local),
    );
    if (time == null || !mounted) return;
    setState(() {
      _shotAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ).toUtc();
    });
  }

  void _start() => Navigator.pop<SeriesSetup>(context, (
    body: _body,
    unit: _unit,
    distance: _distance,
    countingShots: _shots,
    sighters: _sighters,
    rifleId: _rifleId.isEmpty ? null : _rifleId,
    ammunitionId: _ammunitionId.isEmpty ? null : _ammunitionId,
    system: _system,
    shotAt: _shotAt,
  ));

  @override
  Widget build(BuildContext context) {
    final rifles = ref.watch(riflesProvider).value ?? const <Rifle>[];
    final ammunition =
        ref.watch(ammunitionProvider).value ?? const <Ammunition>[];
    final records = _rifleId.isEmpty
        ? const <SightRecord>[]
        : ref.watch(sightRecordsProvider(_rifleId)).value ??
              const <SightRecord>[];

    /// The distance, and the elevation saved for it.
    Choice<int> chip(TargetFace face) {
      final d = face.distance;
      final saved = savedSetting(
        records,
        _ammunitionId.isEmpty ? null : _ammunitionId,
        d,
      );
      var label = '${d.value}${d.unit.name == 'yd' ? 'y' : 'm'}';
      if (saved != null) {
        label += '\nel ${elevationText(saved.record.elevationMoa)}';
        final other = ammunition
            .where((a) => a.id == saved.record.ammunitionId)
            .firstOrNull;
        if (saved.otherAmmunition && other != null) {
          label += '\nfrom ${other.name}';
        }
      }
      return Choice(d.value, label);
    }

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
    final texts = MaterialLocalizations.of(context);
    final local = _shotAt?.toLocal();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  local == null ? 'New series' : 'Enter a past shoot',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (local != null) ...[
                  heading('Date and time'),
                  OutlinedButton(
                    key: const ValueKey('date'),
                    onPressed: _pickDate,
                    child: Text(
                      '${texts.formatMediumDate(local)}, '
                      '${texts.formatTimeOfDay(TimeOfDay.fromDateTime(local))}',
                    ),
                  ),
                ],
                heading('Target'),
                ChoiceRow<RuleBody>(
                  choices: [
                    for (final MapEntry(:key, :value) in _bodies.entries)
                      Choice(key, value),
                  ],
                  selected: _body,
                  onSelected: _setBody,
                ),
                if (_body == RuleBody.dcra)
                  const Text(
                    'Many Canadian matches use ICFRA targets. '
                    'Check your programme.',
                  ),
                heading('Distance'),
                ChoiceRow<DistanceUnit>(
                  choices: [
                    for (final unit in DistanceUnit.values)
                      if (currentFaces(body: _body, unit: unit).isNotEmpty)
                        Choice(unit, unit.name),
                  ],
                  selected: _unit,
                  onSelected: _setUnit,
                ),
                const SizedBox(height: 8),
                ChoiceRow<int>(
                  choices: [for (final face in _faces) chip(face)],
                  selected: _distance,
                  onSelected: (d) => setState(() => _distance = d),
                ),
                heading('Shots'),
                ChoiceRow<int>(
                  choices: [
                    for (final n in _usualShots) Choice(n, '$n'),
                    const Choice(0, 'Other'),
                  ],
                  selected: _other ? 0 : _shots,
                  onSelected: (n) => setState(() {
                    _other = n == 0;
                    if (n != 0) _shots = n;
                  }),
                ),
                if (_other)
                  ValueStepper(
                    label: 'Shots to count',
                    text: '$_shots',
                    keyboardType: TextInputType.number,
                    onDecrement: () => _setShots(_shots - 1),
                    onIncrement: () => _setShots(_shots + 1),
                    onSubmitted: (typed) =>
                        _setShots(int.tryParse(typed) ?? _shots),
                  ),
                heading('Sighters'),
                ChoiceRow<int>(
                  choices: const [
                    Choice(0, '0', semanticLabel: 'No sighters'),
                    Choice(1, '1', semanticLabel: '1 sighter'),
                    Choice(2, '2', semanticLabel: '2 sighters'),
                  ],
                  selected: _sighters,
                  onSelected: (n) => setState(() => _sighters = n),
                ),
                heading('Rifle'),
                ChoiceRow<String>(
                  choices: [
                    const Choice('', 'None'),
                    for (final r in rifles) Choice(r.id, r.name),
                  ],
                  selected: _rifleId,
                  onSelected: (id) => setState(() => _rifleId = id),
                ),
                heading('Ammunition'),
                ChoiceRow<String>(
                  choices: [
                    const Choice('', 'Not recorded'),
                    for (final a in ammunition) Choice(a.id, a.name),
                  ],
                  selected: _ammunitionId,
                  onSelected: (id) => setState(() => _ammunitionId = id),
                ),
                heading('Marking'),
                ChoiceRow<TargetSystem>(
                  choices: const [
                    Choice(TargetSystem.handMarked, 'Hand-marked'),
                    Choice(TargetSystem.electronic, 'Electronic'),
                  ],
                  selected: _system,
                  onSelected: (s) => setState(() => _system = s),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _distance == null ? null : _start,
            style: FilledButton.styleFrom(minimumSize: const Size(48, 56)),
            child: Text(_distance == null ? 'Choose a distance' : 'Start'),
          ),
        ),
      ],
    );
  }
}
