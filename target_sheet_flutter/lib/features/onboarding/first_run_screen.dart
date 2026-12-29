/// The one screen of the first run (04 §3).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';
import 'package:uuid/uuid.dart';

import '../../data/db/database.dart' show utcNow;
import '../../state/providers.dart';
import '../../ui/choice_row.dart';

/// 00-product section 8.
const _rulesNotice =
    'Many associations restrict phones and score-recording apps on the firing '
    'point during competition. Check your match rules and ask the organisers '
    'before using TargetSheet live. You can always enter a shoot afterwards.';

/// Saves `rulesNoticeSeen`; whoever watches the settings then moves on.
class FirstRunScreen extends ConsumerStatefulWidget {
  const FirstRunScreen({super.key});

  @override
  ConsumerState<FirstRunScreen> createState() => _FirstRunScreenState();
}

class _FirstRunScreenState extends ConsumerState<FirstRunScreen> {
  RuleBody? _body;
  bool _saving = false;
  bool _failed = false;

  Future<void> _agree() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final rifles = ref.read(rifleRepositoryProvider);
    final settings = ref.read(settingsRepositoryProvider);
    final body = _body;
    try {
      // One may be left from a first run that was cut short.
      var rifle = (await rifles.watchAll().first).firstOrNull;
      if (rifle == null) {
        final now = utcNow();
        rifle = Rifle(
          id: const Uuid().v4(),
          createdAt: now,
          updatedAt: now,
          name: 'My rifle',
        );
        await rifles.save(rifle);
      }
      final current = await settings.watch().first;
      await settings.save(
        current.copyWith(
          rulesNoticeSeen: true,
          defaultBody: () => body,
          defaultRifleId: () => rifle!.id,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  Text(
                    'Log your shots and keep your sight settings.',
                    style: text.titleLarge,
                  ),
                  const Text(_rulesNotice),
                  Text('Which targets do you shoot?', style: text.titleMedium),
                  ChoiceRow<RuleBody>(
                    choices: const [
                      Choice(RuleBody.nraUk, 'NRA UK'),
                      Choice(RuleBody.icfra, 'ICFRA / NRAA'),
                      Choice(RuleBody.dcra, 'DCRA'),
                    ],
                    selected: _body,
                    onSelected: (body) => setState(() => _body = body),
                  ),
                  if (_failed) const Text('Not saved. Storage may be full.'),
                  FilledButton(
                    onPressed: _body == null || _saving ? null : _agree,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 56),
                    ),
                    child: const Text('I understand'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
