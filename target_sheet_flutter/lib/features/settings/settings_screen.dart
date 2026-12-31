/// Settings (04 §10). Blank plot sheets and Back up and restore come later.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/repositories/settings_repository.dart';
import '../../state/providers.dart';
import '../../ui/choice_row.dart';
import '../../ui/value_stepper.dart';
import '../rifles/rifle_widgets.dart' show PageBody;
import '../shoot/shoot_providers.dart' show shootSettingsProvider;

/// As in pubspec.yaml; a test compares them.
const _version = '1.0.0';

/// 00-product section 8. A test compares it with the first run's.
const _rulesNotice =
    'Many associations restrict phones and score-recording apps on the firing '
    'point during competition. Check your match rules and ask the organisers '
    'before using TargetSheet live. You can always enter a shoot afterwards.';

const _usualShots = [7, 10, 15, 20];

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  /// "Other" is chosen, though the number may be one of the usual ones.
  bool _other = false;

  Future<void> _saving = Future.value();

  /// One at a time, each on what is stored, so that a quick second change
  /// cannot put the first one back.
  void _save(AppSettings Function(AppSettings) change) {
    final repository = ref.read(settingsRepositoryProvider);
    _saving = _saving.then((_) async {
      try {
        await repository.save(change(await repository.watch().first));
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not saved. Storage may be full.')),
        );
      }
    });
  }

  void _setShots(int shots) =>
      _save((s) => s.copyWith(defaultCountingShots: shots.clamp(1, 50)));

  void _showNotice() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: const Text('Rules notice'),
      content: const Text(_rulesNotice),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(shootSettingsProvider);
    final settings = state.value;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: settings == null
            ? Center(
                child: state.hasError
                    ? const Text('Your data could not be opened.')
                    : const CircularProgressIndicator(),
              )
            : PageBody(children: _rows(settings)),
      ),
    );
  }

  List<Widget> _rows(AppSettings s) {
    Widget heading(String text) =>
        Text(text, style: Theme.of(context).textTheme.titleMedium);
    Widget toggle(
      String label,
      bool value,
      AppSettings Function(AppSettings, bool) change, [
      String? note,
    ]) => SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: note == null ? null : Text(note),
      value: value,
      onChanged: (on) => _save((stored) => change(stored, on)),
    );
    final shots = s.defaultCountingShots;
    final other = _other || !_usualShots.contains(shots);

    return [
      heading('Theme'),
      ChoiceRow<ThemeChoice>(
        choices: const [
          Choice(ThemeChoice.system, 'System'),
          Choice(ThemeChoice.light, 'Light'),
          Choice(ThemeChoice.sunlight, 'Sunlight'),
          Choice(ThemeChoice.dark, 'Dark'),
        ],
        selected: s.theme,
        onSelected: (theme) => _save((x) => x.copyWith(theme: theme)),
      ),
      const Divider(),
      toggle(
        'Quiet mode',
        s.quietMode,
        (x, on) => x.copyWith(quietMode: on),
        'Hides every suggested setting.',
      ),
      toggle(
        'Suggest elevation',
        s.suggestElevation,
        (x, on) => x.copyWith(suggestElevation: on),
      ),
      toggle(
        'Suggest wind',
        s.suggestWind,
        (x, on) => x.copyWith(suggestWind: on),
      ),
      toggle(
        'Left-handed',
        s.leftHanded,
        (x, on) => x.copyWith(leftHanded: on),
      ),
      toggle(
        'Keep screen awake',
        s.keepAwake,
        (x, on) => x.copyWith(keepAwake: on),
      ),
      toggle('Vibration', s.haptics, (x, on) => x.copyWith(haptics: on)),
      const Divider(),
      heading('Default target and shots'),
      ChoiceRow<RuleBody>(
        choices: const [
          Choice(RuleBody.nraUk, 'NRA UK'),
          Choice(RuleBody.icfra, 'ICFRA / NRAA'),
          Choice(RuleBody.dcra, 'DCRA'),
        ],
        selected: s.defaultBody,
        onSelected: (body) => _save((x) => x.copyWith(defaultBody: () => body)),
      ),
      ChoiceRow<DistanceUnit>(
        choices: [
          for (final unit in DistanceUnit.values) Choice(unit, unit.name),
        ],
        selected: s.defaultUnit,
        onSelected: (unit) => _save((x) => x.copyWith(defaultUnit: () => unit)),
      ),
      ChoiceRow<int>(
        choices: [
          for (final n in _usualShots) Choice(n, '$n'),
          const Choice(0, 'Other'),
        ],
        selected: other ? 0 : shots,
        onSelected: (n) {
          setState(() => _other = n == 0);
          if (n != 0) _setShots(n);
        },
      ),
      if (other)
        ValueStepper(
          label: 'Shots to count',
          text: '$shots',
          keyboardType: TextInputType.number,
          onDecrement: () => _save(
            (x) => x.copyWith(
              defaultCountingShots: (x.defaultCountingShots - 1).clamp(1, 50),
            ),
          ),
          onIncrement: () => _save(
            (x) => x.copyWith(
              defaultCountingShots: (x.defaultCountingShots + 1).clamp(1, 50),
            ),
          ),
          onSubmitted: (typed) => _setShots(int.tryParse(typed) ?? shots),
        ),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Rules notice'),
        onTap: _showNotice,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Licences'),
        onTap: () => showLicensePage(
          context: context,
          applicationName: 'TargetSheet',
          applicationVersion: _version,
        ),
      ),
      const ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('TargetSheet'),
        subtitle: Text('Version $_version'),
      ),
    ];
  }
}
