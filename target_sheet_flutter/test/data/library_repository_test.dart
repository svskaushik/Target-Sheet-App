// Rifles, ammunition, sight records and settings: drift and fake.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/db/database.dart';
import 'package:target_sheet/data/repositories/ammunition_repository.dart';
import 'package:target_sheet/data/repositories/rifle_repository.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/data/repositories/sight_record_repository.dart';
import 'package:targetsheet_core/core.dart';

import 'fakes/fake_repositories.dart';
import 'support.dart';

typedef Setup = ({
  RifleRepository rifles,
  AmmunitionRepository ammunition,
  SightRecordRepository sights,
  SettingsRepository settings,
  Future<void> Function() close,
});

void main() {
  group('drift', () {
    contract((clock) {
      final db = memoryDatabase();
      return (
        rifles: DriftRifleRepository(db, now: clock.call),
        ammunition: DriftAmmunitionRepository(db, now: clock.call),
        sights: DriftSightRecordRepository(db, now: clock.call),
        settings: DriftSettingsRepository(db, now: clock.call),
        close: db.close,
      );
    });

    test('settings only move updatedAt on keys that changed', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final clock = TestClock();
      final repo = DriftSettingsRepository(db, now: clock.call);
      await repo.save(const AppSettings());
      final first = clock.time;
      clock.advance();
      await repo.save(const AppSettings(quietMode: true));
      final rows = await db.select(db.appSettingsTable).get();
      expect(rows, hasLength(14));
      for (final row in rows) {
        expect(
          row.updatedAt,
          (row.key == 'quietMode' ? clock.time : first).millisecondsSinceEpoch,
          reason: row.key,
        );
      }
    });

    test('settings ignore a key this version does not know', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      await db
          .into(db.appSettingsTable)
          .insert(
            const AppSettingsTableCompanion(
              key: Value('future'),
              valueJson: Value('1'),
              updatedAt: Value(0),
            ),
          );
      expect(
        await DriftSettingsRepository(db).watch().first,
        const AppSettings(),
      );
    });
  });

  group('fake', () {
    contract((clock) {
      return (
        rifles: FakeRifleRepository(now: clock.call),
        ammunition: FakeAmmunitionRepository(now: clock.call),
        sights: FakeSightRecordRepository(now: clock.call),
        settings: FakeSettingsRepository(),
        close: () async {},
      );
    });
  });
}

void contract(Setup Function(TestClock clock) create) {
  late TestClock clock;
  late Setup s;

  setUp(() {
    clock = TestClock();
    s = create(clock);
  });
  tearDown(() => s.close());

  test('rifles: save, order, delete, byId finds deleted, restore', () async {
    await s.rifles.save(rifle('r2', name: 'B', sortOrder: 1));
    await s.rifles.save(
      rifle(
        'r1',
        name: 'A',
      ).copyWith(clicksPerMoa: 8, bulletDiameterMm: 6.71, notes: 'n'),
    );
    expect(
      [for (final r in await s.rifles.watchAll().first) r.id],
      ['r1', 'r2'],
    );
    final r1 = (await s.rifles.byId('r1'))!;
    expect(r1.clicksPerMoa, 8);
    expect(r1.bulletDiameterMm, 6.71);
    expect(r1.notes, 'n');
    expect(r1.createdAt, t0);
    expect(r1.updatedAt, clock.time);

    clock.advance();
    await s.rifles.delete('r1');
    expect([for (final r in await s.rifles.watchAll().first) r.id], ['r2']);
    expect((await s.rifles.byId('r1'))!.deletedAt, clock.time);

    clock.advance();
    await s.rifles.restore('r1');
    final back = (await s.rifles.byId('r1'))!;
    expect(back.deletedAt, isNull);
    expect(back.updatedAt, clock.time);
    expect(await s.rifles.byId('nope'), isNull);
  });

  test('ammunition: save, delete, restore', () async {
    await s.ammunition.save(ammunition('a1').copyWith(notes: 'lot 7'));
    await s.ammunition.delete('a1');
    expect(await s.ammunition.watchAll().first, isEmpty);
    expect((await s.ammunition.byId('a1'))!.name, 'RUAG 155');
    await s.ammunition.restore('a1');
    expect((await s.ammunition.watchAll().first).single.notes, 'lot 7');
  });

  test('sight records: newest exact match, else any ammunition', () async {
    await s.rifles.save(rifle('r1'));
    await s.rifles.save(rifle('r2'));
    await s.ammunition.save(ammunition('a1'));
    await s.ammunition.save(ammunition('a2'));
    DateTime day(int d) => DateTime.utc(2027, 1, d);
    for (final record in [
      sightRecord('old', ammunitionId: 'a1', recordedAt: day(1)),
      sightRecord('new', ammunitionId: 'a1', recordedAt: day(2)),
      sightRecord('other', ammunitionId: 'a2', recordedAt: day(3)),
      sightRecord('metres', distanceUnit: DistanceUnit.m, recordedAt: day(4)),
      sightRecord('rifle2', rifleId: 'r2', recordedAt: day(5)),
    ]) {
      await s.sights.add(record);
    }
    Future<({SightRecord record, bool otherAmmunition})?> current(
      String? ammo, [
      int distance = 600,
    ]) => s.sights.current(
      rifleId: 'r1',
      ammunitionId: ammo,
      distance: Distance(distance, DistanceUnit.yd),
    );

    var got = (await current('a1'))!;
    expect((got.record.id, got.otherAmmunition), ('new', false));
    got = (await current(null))!;
    expect((got.record.id, got.otherAmmunition), ('other', true));
    expect(await current('a1', 500), isNull);

    await s.sights.delete('new');
    expect((await current('a1'))!.record.id, 'old');
    expect(
      [for (final r in await s.sights.watchForRifle('r1').first) r.id],
      ['metres', 'other', 'old'],
    );
    await s.sights.restore('new');
    expect((await current('a1'))!.record, isA<SightRecord>());
    expect((await current('a1'))!.record.id, 'new');
  });

  test('sight records shot at the same time: created last wins', () async {
    await s.rifles.save(rifle('r1'));
    // Added oldest first, then the older one is deleted and restored, which
    // gives it the later updatedAt.
    await s.sights.add(sightRecord('first'));
    await s.sights.add(
      sightRecord(
        'second',
      ).copyWith(createdAt: t0.add(const Duration(minutes: 1))),
    );
    clock.advance();
    await s.sights.delete('first');
    await s.sights.restore('first');
    final got = await s.sights.current(
      rifleId: 'r1',
      distance: const Distance(600, DistanceUnit.yd),
    );
    expect(got!.record.id, 'second');
    expect(
      [for (final r in await s.sights.watchForRifle('r1').first) r.id],
      ['second', 'first'],
    );
  });

  test('sight records keep every field', () async {
    await s.rifles.save(rifle('r1'));
    final record = sightRecord(
      'x',
    ).copyWith(windZeroMoa: -0.75, aperture: '1.1', note: 'n');
    await s.sights.add(record);
    expect((await s.sights.watchForRifle('r1').first).single, record);
  });

  test('settings: defaults', () async {
    final got = await s.settings.watch().first;
    expect(got.theme, ThemeChoice.system);
    expect([
      got.quietMode,
      got.suggestWind,
      got.leftHanded,
      got.rulesNoticeSeen,
    ], everyElement(isFalse));
    expect([
      got.suggestElevation,
      got.keepAwake,
      got.haptics,
    ], everyElement(isTrue));
    expect(got.defaultBody, isNull);
    expect(got.defaultUnit, isNull);
    expect(got.defaultRifleId, isNull);
    expect(got.defaultCountingShots, 10);
    expect(got.lastExportAt, isNull);
    expect(got.seriesSinceExport, 0);
  });

  test('settings: every field set, then cleared', () async {
    final all = AppSettings(
      theme: ThemeChoice.sunlight,
      quietMode: true,
      suggestElevation: false,
      suggestWind: true,
      leftHanded: true,
      keepAwake: false,
      haptics: false,
      defaultBody: RuleBody.dcra,
      defaultUnit: DistanceUnit.m,
      defaultCountingShots: 15,
      defaultRifleId: 'r1',
      rulesNoticeSeen: true,
      lastExportAt: t0,
      seriesSinceExport: 3,
    );
    await s.settings.save(all);
    expect(await s.settings.watch().first, all);

    final cleared = all.copyWith(
      defaultBody: () => null,
      defaultUnit: () => null,
      defaultRifleId: () => null,
      lastExportAt: () => null,
    );
    await s.settings.save(cleared);
    expect(await s.settings.watch().first, cleared);
    expect(cleared.defaultBody, isNull);
  });
}
