/// The database, the repositories and the work to do at app start.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database.dart';
import '../data/repositories/ammunition_repository.dart';
import '../data/repositories/purge.dart';
import '../data/repositories/rifle_repository.dart';
import '../data/repositories/series_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/sight_record_repository.dart';
import '../data/repositories/snapshot_store.dart';

final databaseProvider = Provider<TargetSheetDatabase>((ref) {
  final db = TargetSheetDatabase();
  ref.onDispose(db.close);
  return db;
});

final seriesRepositoryProvider = Provider<SeriesRepository>(
  (ref) => DriftSeriesRepository(ref.watch(databaseProvider)),
);
final rifleRepositoryProvider = Provider<RifleRepository>(
  (ref) => DriftRifleRepository(ref.watch(databaseProvider)),
);
final ammunitionRepositoryProvider = Provider<AmmunitionRepository>(
  (ref) => DriftAmmunitionRepository(ref.watch(databaseProvider)),
);
final sightRecordRepositoryProvider = Provider<SightRecordRepository>(
  (ref) => DriftSightRecordRepository(ref.watch(databaseProvider)),
);
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => DriftSettingsRepository(ref.watch(databaseProvider)),
);
final snapshotStoreProvider = Provider<SnapshotStore>(
  (ref) => DriftSnapshotStore(ref.watch(databaseProvider)),
);

/// Purges old deleted rows. Read once from `main`.
final startupProvider = FutureProvider<void>(
  (ref) => purgeDeleted(
    ref.watch(databaseProvider),
    ref.watch(snapshotStoreProvider),
  ),
);
