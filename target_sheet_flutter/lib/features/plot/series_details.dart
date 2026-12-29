import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../state/providers.dart';
import '../../state/session.dart';
import '../../ui/choice_row.dart';
import '../../ui/value_stepper.dart';
import 'dialogs.dart';

/// Edits are made here and saved together, as one step to undo.
class SeriesDetails extends ConsumerStatefulWidget {
  const SeriesDetails({super.key, required this.series});

  final Series series;

  @override
  ConsumerState<SeriesDetails> createState() => _SeriesDetailsState();
}

class _SeriesDetailsState extends ConsumerState<SeriesDetails> {
  late final _series = widget.series;
  late var _shotAt = _series.shotAt;
  late var _system = _series.targetSystem;
  late var _shots = _series.countingShots;
  late var _sighters = _series.convertibleSighters;
  late var _rifleId = _series.rifleId ?? '';
  late var _ammunitionId = _series.ammunitionId ?? '';
  late final _title = TextEditingController(text: _series.title);
  late final _location = TextEditingController(text: _series.location);
  late final _number = TextEditingController(text: _series.targetNumber);
  late final _aperture = TextEditingController(text: _series.aperture);
  late final _notes = TextEditingController(text: _series.notes);
  var _rifles = <Rifle>[];
  var _ammunition = <Ammunition>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// The lists, plus the one this series uses if it has been deleted since.
  Future<void> _load() async {
    final rifleRepository = ref.read(rifleRepositoryProvider);
    final ammunitionRepository = ref.read(ammunitionRepositoryProvider);
    final rifles = [...await rifleRepository.watchAll().first];
    final ammunition = [...await ammunitionRepository.watchAll().first];
    final rifleId = _series.rifleId, ammunitionId = _series.ammunitionId;
    if (rifleId != null && !rifles.any((r) => r.id == rifleId)) {
      final old = await rifleRepository.byId(rifleId);
      if (old != null) rifles.add(old);
    }
    if (ammunitionId != null && !ammunition.any((a) => a.id == ammunitionId)) {
      final old = await ammunitionRepository.byId(ammunitionId);
      if (old != null) ammunition.add(old);
    }
    if (!mounted) return;
    setState(() {
      _rifles = rifles;
      _ammunition = ammunition;
    });
  }

  @override
  void dispose() {
    for (final c in [_title, _location, _number, _aperture, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final local = _shotAt.toLocal();
    final date = await showDatePicker(
      context: context,
      initialDate: local,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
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

  Future<void> _setSystem(TargetSystem system) async {
    if (system == _system) return;
    final yes = await confirm(
      context,
      message:
          'This updates the gauge and the values worked out from the plot. '
          'Signalled values stay.',
      action: 'Change',
    );
    if (yes && mounted) setState(() => _system = system);
  }

  Future<void> _save() async {
    final rifle = _rifles.where((r) => r.id == _rifleId).firstOrNull;
    final ammunition = _ammunitionId.isEmpty ? null : _ammunitionId;
    final navigator = Navigator.of(context);
    await ref
        .read(seriesSessionProvider.notifier)
        .updateDetails(
          shotAt: _shotAt,
          title: _title.text,
          location: _location.text,
          targetNumber: _number.text,
          aperture: _aperture.text,
          notes: _notes.text,
          rifle: _rifleId == (_series.rifleId ?? '') ? null : () => rifle,
          ammunitionId: () => ammunition,
          targetSystem: _system,
          countingShots: _shots,
          convertibleSighters: _sighters,
        );
    navigator.pop();
  }

  void _setShots(int shots) => setState(() => _shots = shots.clamp(1, 50));

  @override
  Widget build(BuildContext context) {
    final texts = MaterialLocalizations.of(context);
    final local = _shotAt.toLocal();
    final fired = _series.shots.where((s) => s.kind == ShotKind.sighter).length;

    Widget field(String label, TextEditingController text, {int? lines = 1}) =>
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: TextField(
            controller: text,
            maxLines: lines,
            decoration: InputDecoration(labelText: label),
          ),
        );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const CloseButton(),
        title: const Text('Series details'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton(
              key: const ValueKey('date'),
              onPressed: _pickDate,
              child: Text(
                '${texts.formatMediumDate(local)}, '
                '${texts.formatTimeOfDay(TimeOfDay.fromDateTime(local))}',
              ),
            ),
            field('Title', _title),
            field('Location', _location),
            field('Target number', _number),
            heading('Rifle'),
            ChoiceRow<String>(
              choices: [
                const Choice('', 'None'),
                for (final r in _rifles)
                  Choice(
                    r.id,
                    r.deletedAt == null ? r.name : '${r.name} (deleted)',
                  ),
              ],
              selected: _rifleId,
              onSelected: (id) => setState(() => _rifleId = id),
            ),
            heading('Ammunition'),
            ChoiceRow<String>(
              choices: [
                const Choice('', 'Not recorded'),
                for (final a in _ammunition)
                  Choice(
                    a.id,
                    a.deletedAt == null ? a.name : '${a.name} (deleted)',
                  ),
              ],
              selected: _ammunitionId,
              onSelected: (id) => setState(() => _ammunitionId = id),
            ),
            field('Aperture', _aperture),
            field('Notes', _notes, lines: null),
            heading('Marking'),
            ChoiceRow<TargetSystem>(
              choices: const [
                Choice(TargetSystem.handMarked, 'Hand-marked'),
                Choice(TargetSystem.electronic, 'Electronic'),
              ],
              selected: _system,
              onSelected: _setSystem,
            ),
            const SizedBox(height: 12),
            ValueStepper(
              label: 'Shots to count',
              text: '$_shots',
              keyboardType: TextInputType.number,
              onDecrement: () => _setShots(_shots - 1),
              onIncrement: () => _setShots(_shots + 1),
              onSubmitted: (typed) => _setShots(int.tryParse(typed) ?? _shots),
            ),
            heading('Sighters'),
            ChoiceRow<int>(
              key: const ValueKey('sighters'),
              choices: [for (var n = fired; n <= 2; n++) Choice(n, '$n')],
              selected: _sighters,
              onSelected: (n) => setState(() => _sighters = n),
            ),
          ],
        ),
      ),
    );
  }
}
