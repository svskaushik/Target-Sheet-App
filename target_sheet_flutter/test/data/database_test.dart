// Real files, the database path, constraints, snapshots and purge.
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart' as matchers;
import 'package:path/path.dart' as p;
import 'package:target_sheet/data/db/database.dart';
import 'package:target_sheet/data/repositories/ammunition_repository.dart';
import 'package:target_sheet/data/repositories/purge.dart';
import 'package:target_sheet/data/repositories/rifle_repository.dart';
import 'package:target_sheet/data/repositories/series_repository.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/data/repositories/sight_record_repository.dart';
import 'package:target_sheet/data/repositories/snapshot_store.dart';

import 'fakes/fake_repositories.dart';
import 'support.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('ts_db'));
  tearDown(() {
    // Windows may hold a file for a moment after close.
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException catch (_) {}
  });

  TargetSheetDatabase open(String path) =>
      TargetSheetDatabase(NativeDatabase(File(path)));

  test('the file is targetsheet_v2.sqlite in the support folder', () async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    final asked = <String>[];
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async {
        asked.add(call.method);
        return dir.path;
      },
    );
    final db = TargetSheetDatabase();
    await db.customSelect('SELECT 1').get();
    await db.close();
    expect(
      File(p.join(dir.path, 'targetsheet_v2.sqlite')).existsSync(),
      isTrue,
    );
    expect(asked, contains('getApplicationSupportDirectory'));
    expect(asked, isNot(contains('getApplicationDocumentsDirectory')));
  });

  test('a kill between two shots keeps the first', () async {
    final path = p.join(dir.path, 'live.sqlite');
    final db = open(path);
    final repo = DriftSeriesRepository(db);
    final one = series('s1', shots: [shot('a', 0)]);
    await repo.saveSeries(one);

    // Copy what is on disk while the second shot is half written.
    final killed = p.join(dir.path, 'killed.sqlite');
    await expectLater(
      db.transaction(() async {
        await repo.saveSeries(
          one.copyWith(shots: [...one.shots, shot('b', 1)]),
        );
        for (final suffix in ['', '-journal', '-wal']) {
          final file = File('$path$suffix');
          if (file.existsSync()) file.copySync('$killed$suffix');
        }
        throw StateError('killed');
      }),
      throwsStateError,
    );

    final after = open(killed);
    final got = await DriftSeriesRepository(after).byId('s1');
    expect([for (final s in got!.shots) s.id], ['a']);
    await after.close();

    // A second connection, with the first never closed cleanly, agrees.
    final second = open(path);
    expect((await DriftSeriesRepository(second).byId('s1'))!.shots.length, 1);
    await second.close();
    await db.close();
  });

  test('foreign keys are on and nothing cascades', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await expectLater(
      DriftSeriesRepository(db).saveSeries(series('s1', rifleId: 'nobody')),
      throwsA(anything),
    );
    await DriftSeriesRepository(
      db,
    ).saveSeries(series('s2', shots: [shot('a', 0, seriesId: 's2')]));
    await expectLater(db.delete(db.seriesTable).go(), throwsA(anything));
    expect(await db.select(db.shots).get(), hasLength(1));
  });

  test('x and y are both set or neither', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await expectLater(
      DriftSeriesRepository(
        db,
      ).saveSeries(series('s1', shots: [shot('a', 0).copyWith(xMm: () => 1)])),
      throwsA(anything),
    );
  });

  test('snapshots keep the last three, each a readable copy', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await DriftSeriesRepository(db).saveSeries(series('s1'));
    final store = DriftSnapshotStore(db, supportDirectory: () async => dir);
    final folder = Directory(p.join(dir.path, 'snapshots'));
    List<String> names() =>
        folder.listSync().map((f) => p.basename(f.path)).toList()..sort();

    await store.take();
    final first = names().single;
    for (var i = 0; i < 3; i++) {
      await store.take();
    }
    expect(names(), hasLength(3));
    expect(names(), isNot(contains(first)));

    final copy = open(p.join(folder.path, names().last));
    expect(await DriftSeriesRepository(copy).byId('s1'), matchers.isNotNull);
    await copy.close();
  });

  group('purge', () {
    late TargetSheetDatabase db;
    late TestClock clock;
    late FakeSnapshotStore snapshots;
    late DriftSeriesRepository repo;
    late DriftRifleRepository rifles;
    late DriftAmmunitionRepository ammo;
    late DriftSightRecordRepository sights;

    setUp(() {
      db = memoryDatabase();
      clock = TestClock();
      snapshots = FakeSnapshotStore();
      repo = DriftSeriesRepository(db, now: clock.call);
      rifles = DriftRifleRepository(db, now: clock.call);
      ammo = DriftAmmunitionRepository(db, now: clock.call);
      sights = DriftSightRecordRepository(db, now: clock.call);
    });
    tearDown(() => db.close());

    Future<void> purge() => purgeDeleted(db, snapshots, now: clock.call);
    void wait(int days) => clock.advance(Duration(days: days));

    test('rows stay for 30 days, then go, after a snapshot', () async {
      await repo.saveSeries(series('s1', shots: [shot('a', 0), shot('b', 1)]));
      final got = (await repo.byId('s1'))!;
      await repo.saveSeries(got.copyWith(shots: [got.shots.first]));

      wait(30);
      await purge();
      expect(await db.select(db.shots).get(), hasLength(2));
      expect(snapshots.taken, 0);

      wait(1);
      await purge();
      expect([for (final r in await db.select(db.shots).get()) r.id], ['a']);
      expect(snapshots.taken, 1);

      // Nothing left to purge, so the older snapshots are not pushed out.
      await purge();
      expect(snapshots.taken, 1);
    });

    test('nothing is purged if the snapshot fails', () async {
      await repo.saveSeries(series('s1', shots: [shot('a', 0)]));
      await repo.deleteSeries('s1');
      wait(31);
      snapshots.failWith = const FileSystemException('full');
      await expectLater(purge(), throwsA(isA<FileSystemException>()));
      expect(await db.select(db.shots).get(), hasLength(1));
    });

    test('a purged series takes its shots; its sight record stays', () async {
      await rifles.save(rifle('r1'));
      await repo.saveSeries(series('s1', shots: [shot('a', 0)]));
      await sights.add(sightRecord('x', sourceSeriesId: 's1'));
      await repo.deleteSeries('s1');
      wait(31);
      await purge();
      expect(await db.select(db.seriesTable).get(), isEmpty);
      expect(await db.select(db.shots).get(), isEmpty);
      final record = (await sights.watchForRifle('r1').first).single;
      expect(record.sourceSeriesId, matchers.isNull);
      expect(record.updatedAt, t0);
    });

    test('a deleted rifle still used by a series keeps its name', () async {
      await rifles.save(rifle('r1'));
      await ammo.save(ammunition('a1'));
      await rifles.save(rifle('unused'));
      await ammo.save(ammunition('unused'));
      await repo.saveSeries(series('s1', rifleId: 'r1', ammunitionId: 'a1'));
      for (final id in ['r1', 'unused']) {
        await rifles.delete(id);
      }
      for (final id in ['a1', 'unused']) {
        await ammo.delete(id);
      }
      wait(31);
      await purge();
      expect((await rifles.byId('r1'))!.name, 'Tikka');
      expect((await ammo.byId('a1'))!.name, 'RUAG 155');
      expect(await rifles.byId('unused'), matchers.isNull);
      expect(await ammo.byId('unused'), matchers.isNull);
      expect(snapshots.taken, 1);
      await purge();
      expect(snapshots.taken, 1);
    });

    test('a rifle used by a sight record or the default stays', () async {
      await rifles.save(rifle('r1'));
      await rifles.save(rifle('r2'));
      await sights.add(sightRecord('x'));
      await DriftSettingsRepository(
        db,
      ).save(const AppSettings(defaultRifleId: 'r2'));
      await rifles.delete('r1');
      await rifles.delete('r2');
      wait(31);
      await purge();
      expect(await rifles.byId('r1'), matchers.isNotNull);
      expect(await rifles.byId('r2'), matchers.isNotNull);
      expect(snapshots.taken, 0);
    });

    test('a deleted sight record goes, and then its rifle', () async {
      await rifles.save(rifle('r1'));
      await sights.add(sightRecord('x'));
      await sights.delete('x');
      await rifles.delete('r1');
      wait(31);
      await purge();
      expect(await db.select(db.sightRecords).get(), isEmpty);
      expect(await rifles.byId('r1'), matchers.isNull);
    });

    test('a series with a shot that is not yet old is kept', () async {
      await repo.saveSeries(series('s1', shots: [shot('a', 0)]));
      await repo.deleteSeries('s1');
      wait(31);
      await (db.update(
        db.shots,
      )).write(const ShotsCompanion(deletedAt: Value(null)));
      await purge();
      expect(await db.select(db.seriesTable).get(), hasLength(1));
      expect(await db.select(db.shots).get(), hasLength(1));
      expect(snapshots.taken, 0);
    });
  });
}
