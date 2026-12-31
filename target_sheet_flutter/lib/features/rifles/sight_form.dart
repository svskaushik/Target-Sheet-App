/// A sight setting added by hand (04 §8, 02 §9).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';
import 'package:uuid/uuid.dart';

import '../../state/providers.dart';
import '../../ui/choice_row.dart';
import '../plot/sight_text.dart';
import '../shoot/shoot_providers.dart';
import 'rifle_widgets.dart';

/// Wind is a number and a side, never typed letters.
enum _Side { left, right }

class SightForm extends ConsumerStatefulWidget {
  const SightForm({
    super.key,
    required this.rifleId,
    required this.unit,
    this.distance,
    this.last,
  });

  final String rifleId;
  final DistanceUnit unit;
  final int? distance;

  /// Its aperture and ammunition are carried over, and at the same distance
  /// its wind zero. The elevation is always typed.
  final SightRecord? last;

  @override
  ConsumerState<SightForm> createState() => _SightFormState();
}

class _SightFormState extends ConsumerState<SightForm> {
  late final double _lastWind = widget.distance == null
      ? 0
      : widget.last?.windZeroMoa ?? 0;
  late final _distance = TextEditingController(
    text: widget.distance?.toString() ?? '',
  );
  final _elevation = TextEditingController();
  late final _wind = TextEditingController(
    text: _lastWind == 0 ? '' : elevText(_lastWind.abs()),
  );
  late final _aperture = TextEditingController(text: widget.last?.aperture);
  final _note = TextEditingController();
  late var _unit = widget.unit;
  late _Side? _side = _lastWind == 0
      ? null
      : (_lastWind < 0 ? _Side.left : _Side.right);
  late var _ammunitionId = widget.last?.ammunitionId ?? '';
  String? _distanceError, _elevationError, _windError;
  bool _failed = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_distance, _elevation, _wind, _aperture, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final distance = int.tryParse(_distance.text.trim());
    final elevation = parseElev(_elevation.text);
    final windTyped = _wind.text.trim();
    final wind = windTyped.isEmpty ? 0.0 : parseElev(windTyped);
    setState(() {
      _distanceError = distance == null || distance <= 0
          ? 'Enter a distance.'
          : null;
      _elevationError = elevation == null ? 'Enter the elevation.' : null;
      _windError = wind == null || wind < 0
          ? 'Enter a number.'
          : wind != 0 && _side == null
          ? 'Choose Left or Right.'
          : null;
    });
    if (_distanceError != null ||
        _elevationError != null ||
        _windError != null ||
        _saving) {
      return;
    }
    _saving = true;
    final now = DateTime.now().toUtc();
    // An ammunition that has since been deleted is not carried over.
    final known = ref.read(ammunitionProvider).value ?? const <Ammunition>[];
    try {
      await ref
          .read(sightRecordRepositoryProvider)
          .add(
            SightRecord(
              id: const Uuid().v4(),
              createdAt: now,
              updatedAt: now,
              rifleId: widget.rifleId,
              ammunitionId: known.any((a) => a.id == _ammunitionId)
                  ? _ammunitionId
                  : null,
              distanceValue: distance!,
              distanceUnit: _unit,
              elevationMoa: elevation!,
              windZeroMoa: wind == 0 || _side == _Side.right ? wind! : -wind!,
              aperture: _aperture.text.trim(),
              note: _note.text.trim(),
              recordedAt: now,
            ),
          );
    } on Object {
      _saving = false;
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ammunition =
        ref.watch(ammunitionProvider).value ?? const <Ammunition>[];
    final body = ref.watch(shootSettingsProvider).value?.defaultBody;
    final distances = {
      for (final face in currentFaces(body: body, unit: _unit))
        face.distance.value,
    }.toList()..sort();
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return FormPage(
      title: 'Add setting',
      failed: _failed,
      onSave: _save,
      children: [
        ChoiceRow<DistanceUnit>(
          choices: const [
            Choice(DistanceUnit.yd, 'yd', semanticLabel: 'Yards'),
            Choice(DistanceUnit.m, 'm', semanticLabel: 'Metres'),
          ],
          selected: _unit,
          onSelected: (u) => setState(() => _unit = u),
        ),
        ChoiceRow<int>(
          choices: [
            for (final d in distances)
              Choice(d, '$d${_unit == DistanceUnit.yd ? 'y' : 'm'}'),
          ],
          selected: int.tryParse(_distance.text),
          onSelected: (d) => setState(() => _distance.text = '$d'),
        ),
        Field(
          name: 'distance',
          label: 'Other distance',
          controller: _distance,
          error: _distanceError,
          keyboardType: TextInputType.number,
        ),
        Field(
          name: 'elevation',
          label: 'Elevation (MOA)',
          controller: _elevation,
          error: _elevationError,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          autofocus: widget.distance != null,
        ),
        Field(
          name: 'wind',
          label: 'Wind zero (MOA)',
          controller: _wind,
          error: _windError,
          keyboardType: decimal,
        ),
        ChoiceRow<_Side>(
          choices: const [
            Choice(_Side.left, 'Left'),
            Choice(_Side.right, 'Right'),
          ],
          selected: _side,
          onSelected: (s) => setState(() => _side = s),
        ),
        Field(name: 'aperture', label: 'Aperture', controller: _aperture),
        if (ammunition.isNotEmpty) ...[
          Text('Ammunition', style: Theme.of(context).textTheme.titleMedium),
          ChoiceRow<String>(
            choices: [
              const Choice('', 'Not recorded'),
              for (final a in ammunition) Choice(a.id, a.name),
            ],
            selected: _ammunitionId,
            onSelected: (id) => setState(() => _ammunitionId = id),
          ),
        ],
        Field(name: 'note', label: 'Note', controller: _note),
      ],
    );
  }
}
