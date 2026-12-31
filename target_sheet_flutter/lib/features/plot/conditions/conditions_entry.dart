import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../../state/session.dart';
import '../dialogs.dart';
import 'conditions_sheet.dart';

/// Conditions under More: opens the sheet and saves what was changed.
class ConditionsEntry extends StatelessWidget {
  const ConditionsEntry({super.key});

  @override
  Widget build(BuildContext context) =>
      ListTile(title: const Text('Conditions'), onTap: () => _open(context));

  /// Closes More first, so this widget is gone by the time the sheet closes.
  /// The edits are saved then, however it was closed, as one step to undo.
  Future<void> _open(BuildContext context) async {
    final container = ProviderScope.containerOf(context);
    final series = container.read(seriesSessionProvider).value!;
    final before = Conditions.fromJson(
      jsonDecode(series.conditionsJson) as Map<String, Object?>,
    );
    var edited = before;
    final navigator = Navigator.of(context)..pop();
    await showScrollingSheet<void>(
      navigator.context,
      (_) => ConditionsSheet(
        seriesId: series.id,
        initial: before,
        onChanged: (next) => edited = next,
      ),
    );
    if (edited == before) return;
    if (container.read(seriesSessionProvider).value?.id != series.id) return;
    await container
        .read(seriesSessionProvider.notifier)
        .updateDetails(conditionsJson: jsonEncode(edited.toJson()));
  }
}
