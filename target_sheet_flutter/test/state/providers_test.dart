import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/rifle_repository.dart';
import 'package:target_sheet/data/repositories/series_repository.dart';
import 'package:target_sheet/state/providers.dart';

import '../data/fakes/fake_repositories.dart';
import '../data/support.dart';

void main() {
  ProviderContainer container(FakeSnapshotStore snapshots) {
    final db = memoryDatabase();
    addTearDown(db.close);
    return ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        databaseProvider.overrideWithValue(db),
        snapshotStoreProvider.overrideWithValue(snapshots),
      ],
    );
  }

  test('repositories use the database', () async {
    final c = container(FakeSnapshotStore());
    expect(c.read(seriesRepositoryProvider), isA<DriftSeriesRepository>());
    final rifles = c.read(rifleRepositoryProvider);
    expect(rifles, isA<DriftRifleRepository>());
    await rifles.save(rifle('r1'));
    expect(await c.read(rifleRepositoryProvider).byId('r1'), isNotNull);
    c.read(ammunitionRepositoryProvider);
    c.read(sightRecordRepositoryProvider);
    c.read(settingsRepositoryProvider);
  });

  test('startup purges rows deleted long ago, after a snapshot', () async {
    final snapshots = FakeSnapshotStore();
    final c = container(snapshots);
    final old = DriftRifleRepository(
      c.read(databaseProvider),
      now: () => DateTime.utc(2000),
    );
    await old.save(rifle('r1'));
    await old.delete('r1');

    await c.read(startupProvider.future);
    expect(snapshots.taken, 1);
    expect(await c.read(rifleRepositoryProvider).byId('r1'), isNull);
  });
}
