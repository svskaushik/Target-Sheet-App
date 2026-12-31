/// Series deleted in the last 30 days (03 section 1).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../state/providers.dart';
import '../../../state/session.dart';
import '../../../ui/empty_state.dart';
import 'book_providers.dart';
import 'series_row.dart';

class RecentlyDeletedScreen extends ConsumerWidget {
  const RecentlyDeletedScreen({super.key});

  Future<void> _restore(WidgetRef ref, String id) async {
    final container = ProviderScope.containerOf(ref.context);
    await ref.read(seriesRepositoryProvider).restoreSeries(id);
    // A restored series may be the one in progress.
    container.invalidate(seriesSessionProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deleted = ref.watch(deletedSeriesProvider).value;
    final rifles = ref.watch(bookRifleNamesProvider).value ?? const {};

    return Scaffold(
      appBar: AppBar(title: const Text('Recently deleted')),
      body: deleted == null
          ? const Center(child: CircularProgressIndicator())
          : deleted.isEmpty
          ? const SingleChildScrollView(
              child: EmptyState(message: 'Nothing deleted.'),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView.separated(
                  itemCount: deleted.length + 1,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Deleted series are kept for 30 days.'),
                      );
                    }
                    final s = deleted[i - 1];
                    return SeriesRow(
                      key: ValueKey('series-${s.id}'),
                      series: s,
                      rifle: rifles[s.rifleId],
                      date: dayText(s.shotAt),
                      trailing: IconButton(
                        key: ValueKey('restore-${s.id}'),
                        tooltip: 'Restore',
                        icon: const Icon(Icons.restore),
                        onPressed: () => _restore(ref, s.id),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
