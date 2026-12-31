/// Rifle details, and the ammunition names (04 §8).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';
import 'package:uuid/uuid.dart';

import '../../state/providers.dart';
import '../plot/sight_text.dart';
import '../shoot/shoot_providers.dart';
import 'rifle_widgets.dart';

/// Pops true if the rifle was deleted.
class RifleForm extends ConsumerStatefulWidget {
  const RifleForm({super.key, this.rifle});

  /// Null to add one.
  final Rifle? rifle;

  @override
  ConsumerState<RifleForm> createState() => _RifleFormState();
}

class _RifleFormState extends ConsumerState<RifleForm> {
  late final _name = TextEditingController(text: widget.rifle?.name);
  late final _clicks = TextEditingController(
    text: '${widget.rifle?.clicksPerMoa ?? 4}',
  );
  late final _bullet = TextEditingController(
    text: '${widget.rifle?.bulletDiameterMm ?? 7.82}',
  );
  late final _notes = TextEditingController(text: widget.rifle?.notes);
  String? _nameError, _clicksError, _bulletError;
  bool _failed = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _clicks, _bullet, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final clicks = int.tryParse(_clicks.text.trim());
    final bullet = parseElev(_bullet.text);
    setState(() {
      _nameError = name.isEmpty ? 'Enter a name.' : null;
      _clicksError = clicks == null || clicks <= 0
          ? 'Enter a whole number above 0.'
          : null;
      _bulletError = bullet == null || bullet <= 0
          ? 'Enter a number above 0.'
          : null;
    });
    if (_nameError != null ||
        _clicksError != null ||
        _bulletError != null ||
        _saving) {
      return;
    }
    _saving = true;
    final now = DateTime.now().toUtc();
    final rifles = ref.read(riflesProvider).value ?? const <Rifle>[];
    final rifle =
        widget.rifle ??
        Rifle(
          id: const Uuid().v4(),
          createdAt: now,
          updatedAt: now,
          name: name,
          // Listed after those already there.
          sortOrder: rifles.isEmpty ? 0 : rifles.last.sortOrder + 1,
        );
    try {
      await ref
          .read(rifleRepositoryProvider)
          .save(
            rifle.copyWith(
              name: name,
              clicksPerMoa: clicks,
              bulletDiameterMm: bullet,
              notes: _notes.text.trim(),
            ),
          );
    } on Object {
      _saving = false;
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (mounted) Navigator.pop(context, false);
  }

  Future<void> _delete(Rifle rifle) async {
    final repo = ref.read(rifleRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.delete(rifle.id);
    showUndo(messenger, 'Rifle deleted', () => repo.restore(rifle.id));
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _nameAmmunition([Ammunition? existing]) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: existing?.name ?? ''),
    );
    if (name == null || name.isEmpty || !mounted) return;
    final now = DateTime.now().toUtc();
    final ammunition =
        existing ??
        Ammunition(
          id: const Uuid().v4(),
          createdAt: now,
          updatedAt: now,
          name: name,
        );
    try {
      await ref
          .read(ammunitionRepositoryProvider)
          .save(ammunition.copyWith(name: name));
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _deleteAmmunition(Ammunition a) async {
    final repo = ref.read(ammunitionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.delete(a.id);
    showUndo(messenger, '${a.name} deleted', () => repo.restore(a.id));
  }

  @override
  Widget build(BuildContext context) {
    final ammunition =
        ref.watch(ammunitionProvider).value ?? const <Ammunition>[];
    ref.watch(riflesProvider); // Loaded before saving reads the order.
    final rifle = widget.rifle;

    return FormPage(
      title: rifle == null ? 'Add rifle' : 'Rifle details',
      failed: _failed,
      onSave: _save,
      children: [
        Field(
          name: 'name',
          label: 'Name',
          controller: _name,
          error: _nameError,
          autofocus: rifle == null,
        ),
        Field(
          name: 'clicks',
          label: 'Clicks per MOA',
          controller: _clicks,
          error: _clicksError,
          keyboardType: TextInputType.number,
        ),
        Field(
          name: 'bullet',
          label: 'Bullet diameter (mm)',
          controller: _bullet,
          error: _bulletError,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        Field(name: 'notes', label: 'Notes', controller: _notes),
        const Divider(),
        Text(
          'Ammunition, for all rifles',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final a in ammunition)
          Row(
            children: [
              Expanded(
                child: ListTile(
                  title: Text(a.name),
                  onTap: () => _nameAmmunition(a),
                ),
              ),
              IconButton(
                tooltip: 'Delete ${a.name}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteAmmunition(a),
              ),
            ],
          ),
        OutlinedButton(
          onPressed: _nameAmmunition,
          child: const Text('Add ammunition'),
        ),
        if (rifle != null) ...[
          const Divider(),
          OutlinedButton.icon(
            onPressed: () => _delete(rifle),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete rifle'),
          ),
        ],
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _done() => Navigator.pop(context, _name.text.trim());

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    content: TextField(
      key: const ValueKey('ammunition'),
      controller: _name,
      autofocus: true,
      stylusHandwritingEnabled: false,
      decoration: const InputDecoration(labelText: 'Ammunition name'),
      onSubmitted: (_) => _done(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _done, child: const Text('OK')),
    ],
  );
}
