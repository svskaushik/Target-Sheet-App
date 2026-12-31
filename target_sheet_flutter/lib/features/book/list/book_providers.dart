import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../../state/providers.dart';
import '../../../state/session.dart';
import '../../shoot/shoot_providers.dart';

final deletedSeriesProvider = StreamProvider<List<Series>>(
  (ref) => ref.watch(seriesRepositoryProvider).watchDeleted(),
);

/// Rifle names by id, for every rifle a series in the Book was shot with.
final bookRifleNamesProvider = FutureProvider<Map<String, String>>((ref) async {
  final repository = ref.watch(rifleRepositoryProvider);
  final live = ref.watch(riflesProvider.future);
  final finished = ref.watch(finishedSeriesProvider.future);
  final deleted = ref.watch(deletedSeriesProvider.future);

  final names = {for (final r in await live) r.id: r.name};
  for (final s in [...await finished, ...await deleted]) {
    final id = s.rifleId;
    if (id == null || names.containsKey(id)) continue;
    final gone = await repository.byId(id);
    if (gone != null) names[id] = '${gone.name} (deleted)';
  }
  return names;
});

/// A restored series may be the one in progress. With a series already open,
/// reloading would close one being edited, so it is left alone.
void reloadSessionAfterRestore(ProviderContainer container) {
  if (container.read(seriesSessionProvider).value == null) {
    container.invalidate(seriesSessionProvider);
  }
}
