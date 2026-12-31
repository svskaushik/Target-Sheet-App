import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../state/session.dart';
import '../dialogs.dart';
import 'conditions_sheet.dart';
import 'stored_conditions.dart';

/// Conditions under More: opens the sheet and saves what was changed.
class ConditionsEntry extends StatelessWidget {
  const ConditionsEntry({super.key});

  @override
  Widget build(BuildContext context) =>
      ListTile(title: const Text('Conditions'), onTap: () => _open(context));

  /// Closes More first, so this widget is gone while the sheet is up. Every
  /// change is saved as it is made.
  Future<void> _open(BuildContext context) async {
    final container = ProviderScope.containerOf(context);
    final series = container.read(seriesSessionProvider).value!;
    final stored = StoredConditions(series.conditionsJson);
    var saved = stored.known;
    final navigator = Navigator.of(context)..pop();
    await showScrollingSheet<void>(
      navigator.context,
      (_) => ConditionsSheet(
        seriesId: series.id,
        initial: stored.known,
        onChanged: (next) {
          if (next == saved) return;
          saved = next;
          container
              .read(seriesSessionProvider.notifier)
              .updateDetails(conditionsJson: stored.encode(next));
        },
      ),
    );
  }
}
