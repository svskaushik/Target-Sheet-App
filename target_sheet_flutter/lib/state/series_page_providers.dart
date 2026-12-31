/// What the series page reads (04 §7).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../data/repositories/settings_repository.dart';
import 'providers.dart';

/// Null when it is not among the finished series.
final finishedSeriesByIdProvider = StreamProvider.autoDispose
    .family<Series?, String>(
      (ref, id) => ref
          .watch(seriesRepositoryProvider)
          .watchFinished()
          .map((all) => all.where((s) => s.id == id).firstOrNull),
    );

/// Also finds a deleted rifle, so that it can still be named.
final seriesRifleProvider = FutureProvider.autoDispose.family<Rifle?, String>(
  (ref, id) => ref.watch(rifleRepositoryProvider).byId(id),
);
final seriesAmmunitionProvider = FutureProvider.autoDispose
    .family<Ammunition?, String>(
      (ref, id) => ref.watch(ammunitionRepositoryProvider).byId(id),
    );
final seriesSightRecordsProvider = StreamProvider.autoDispose
    .family<List<SightRecord>, String>(
      (ref, rifleId) =>
          ref.watch(sightRecordRepositoryProvider).watchForRifle(rifleId),
    );
final seriesPageSettingsProvider = StreamProvider.autoDispose<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
