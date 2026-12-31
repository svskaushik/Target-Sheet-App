/// The Rifles tab (04 §8).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ui/empty_state.dart';
import '../shoot/shoot_providers.dart';
import 'rifle_form.dart';
import 'rifle_page.dart';
import 'rifle_widgets.dart';

class RiflesScreen extends ConsumerWidget {
  const RiflesScreen({super.key, this.actions = const []});

  /// For the app bar.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(riflesProvider);
    final rifles = state.value;
    void add() => openPage(context, const RifleForm());

    return Scaffold(
      appBar: AppBar(title: const Text('Rifles'), actions: actions),
      floatingActionButton: rifles == null || rifles.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              onPressed: add,
              icon: const Icon(Icons.add),
              label: const Text('Add rifle'),
            ),
      body: rifles == null
          ? Center(
              child: state.hasError
                  ? const Text('Your data could not be opened.')
                  : const CircularProgressIndicator(),
            )
          : PageBody(
              children: [
                if (rifles.isEmpty)
                  EmptyState(
                    message: 'Add a rifle to keep its sight settings.',
                    actions: [
                      FilledButton(
                        onPressed: add,
                        child: const Text('Add rifle'),
                      ),
                    ],
                  ),
                for (final r in rifles)
                  Card(
                    margin: EdgeInsets.zero,
                    child: ListTile(
                      minTileHeight: 64,
                      title: Text(r.name),
                      subtitle: Text('${r.clicksPerMoa} clicks per MOA'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openPage(context, RiflePage(rifleId: r.id)),
                    ),
                  ),
              ],
            ),
    );
  }
}
