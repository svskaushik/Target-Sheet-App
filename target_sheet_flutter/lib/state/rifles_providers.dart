/// Names that are still readable after a delete (04 §8), and where a saved
/// sight setting came from.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../features/shoot/shoot_providers.dart';
import 'providers.dart';

String _label(String name, DateTime? deletedAt) =>
    deletedAt == null ? name : '$name (deleted)';

/// Null when there is no such rifle.
final rifleLabelProvider = FutureProvider.family<String?, String>((
  ref,
  id,
) async {
  ref.watch(riflesProvider); // Reads again after a change.
  final r = await ref.watch(rifleRepositoryProvider).byId(id);
  return r == null ? null : _label(r.name, r.deletedAt);
});

final ammunitionLabelProvider = FutureProvider.family<String?, String>((
  ref,
  id,
) async {
  ref.watch(ammunitionProvider);
  final a = await ref.watch(ammunitionRepositoryProvider).byId(id);
  return a == null ? null : _label(a.name, a.deletedAt);
});

/// Also finds a deleted series.
final sourceSeriesProvider = FutureProvider.autoDispose.family<Series?, String>(
  (ref, id) => ref.watch(seriesRepositoryProvider).byId(id),
);
