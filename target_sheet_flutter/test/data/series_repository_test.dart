// The same tests run against the drift repository and the fake.
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/ammunition_repository.dart';
import 'package:target_sheet/data/repositories/rifle_repository.dart';
import 'package:target_sheet/data/repositories/series_repository.dart';
import 'package:targetsheet_core/core.dart';

import 'fakes/fake_repositories.dart';
import 'support.dart';

typedef Setup = ({
  SeriesRepository repo,
  RifleRepository rifles,
  AmmunitionRepository ammunition,
  Future<void> Function() close,
});

void main() {
  group('drift', () {
    contract((clock) {
      final db = memoryDatabase();
      return (
        repo: DriftSeriesRepository(db, now: clock.call),
        rifles: DriftRifleRepository(db, now: clock.call),
        ammunition: DriftAmmunitionRepository(db, now: clock.call),
        close: db.close,
      );
    });

    test('a failed save writes nothing, and a retry succeeds', () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final repo = DriftSeriesRepository(db);
      await repo.saveSeries(series('s1', shots: [shot('a', 0)]));
      final before = await repo.byId('s1');

      // The second shot has no zone, so the database refuses it.
      final bad = Shot(
        id: 'b',
        createdAt: t0,
        updatedAt: t0,
        seriesId: 's1',
        seq: 1,
        kind: ShotKind.scoring,
      );
      await expectLater(
        repo.saveSeries(before!.copyWith(title: 'x', shots: [bad])),
        throwsA(anything),
      );
      expect(await repo.byId('s1'), before);

      await repo.saveSeries(
        before.copyWith(shots: [...before.shots, shot('b', 1)]),
      );
      expect((await repo.byId('s1'))!.shots, hasLength(2));
    });
  });

  group('fake', () {
    contract((clock) {
      return (
        repo: FakeSeriesRepository(now: clock.call),
        rifles: FakeRifleRepository(now: clock.call),
        ammunition: FakeAmmunitionRepository(now: clock.call),
        close: () async {},
      );
    });
  });
}

void contract(Setup Function(TestClock clock) create) {
  late TestClock clock;
  late Setup s;
  late SeriesRepository repo;

  setUp(() {
    clock = TestClock();
    s = create(clock);
    repo = s.repo;
  });
  tearDown(() => s.close());

  Future<List<String>> liveIds([String id = 's1']) async => [
    for (final x in (await repo.byId(id))!.shots) x.id,
  ];

  Future<void> saveThree() => repo.saveSeries(
    series('s1', shots: [shot('a', 0), shot('b', 1), shot('c', 2)]),
  );

  test('every field set survives a reload', () async {
    await s.rifles.save(rifle('r1'));
    await s.ammunition.save(ammunition('a1'));
    await repo.saveSeries(fullSeries());
    expect(
      await repo.byId('full'),
      fullSeries().copyWith(updatedAt: clock.time),
    );
  });

  test('every nullable field empty survives a reload', () async {
    final bare = series('s1', shots: [shot('a', 0)]);
    await repo.saveSeries(bare);
    expect(await repo.byId('s1'), bare.copyWith(updatedAt: clock.time));
  });

  test('saving clears fields set to null', () async {
    await s.rifles.save(rifle('r1'));
    await s.ammunition.save(ammunition('a1'));
    await repo.saveSeries(fullSeries());
    final cleared = fullSeries().copyWith(
      conversion: () => null,
      rifleId: () => null,
      currentElevMoa: () => null,
      shots: [
        fullSeries().shots.first.copyWith(
          windMoa: () => null,
          call: () => null,
          xMm: () => null,
          yMm: () => null,
        ),
      ],
    );
    await repo.saveSeries(cleared);
    final got = (await repo.byId('full'))!;
    expect(got, cleared.copyWith(updatedAt: clock.time));
  });

  test('saving always moves updatedAt', () async {
    await saveThree();
    clock.advance();
    final got = (await repo.byId('s1'))!;
    await repo.saveSeries(
      got.copyWith(
        shots: [
          got.shots[0].copyWith(note: 'edit'),
          ...got.shots.skip(1),
        ],
      ),
    );
    expect((await repo.byId('s1'))!.updatedAt, clock.time);
  });

  test('delete a shot, then undo', () async {
    await saveThree();
    final before = (await repo.byId('s1'))!;
    await repo.saveSeries(
      before.copyWith(shots: [before.shots[0], before.shots[2]]),
    );
    expect(await liveIds(), ['a', 'c']);
    await repo.saveSeries(before);
    expect((await repo.byId('s1'))!.shots, before.shots);
  });

  test('delete a shot, then delete and restore its series', () async {
    await saveThree();
    final before = (await repo.byId('s1'))!;
    clock.advance();
    await repo.saveSeries(
      before.copyWith(shots: [before.shots[0], before.shots[2]]),
    );
    clock.advance();
    await repo.deleteSeries('s1');

    final deleted = (await repo.byId('s1'))!;
    expect(deleted.deletedAt, clock.time);
    expect([for (final x in deleted.shots) x.id], ['a', 'c']);
    expect(deleted.shots.map((x) => x.deletedAt), everyElement(clock.time));
    expect(await repo.watchFinished().first, isEmpty);
    expect((await repo.watchDeleted().first).single.shots, hasLength(2));

    // Deleting again must not move the stamp that restore depends on.
    clock.advance();
    await repo.deleteSeries('s1');
    await repo.restoreSeries('s1');

    final back = (await repo.byId('s1'))!;
    expect(back.deletedAt, isNull);
    expect(back.updatedAt, clock.time);
    expect([for (final x in back.shots) x.id], ['a', 'c']);
    expect(back.shots.map((x) => x.deletedAt), everyElement(isNull));
    expect(await repo.watchDeleted().first, isEmpty);
  });

  test('restoring a second series in progress finishes it', () async {
    final a = series(
      's1',
      status: SeriesStatus.inProgress,
      shots: [shot('a', 0), shot('b', 1)],
    );
    await repo.saveSeries(a);
    await repo.deleteSeries('s1');
    await repo.saveSeries(series('s2', status: SeriesStatus.inProgress));
    clock.advance();
    await repo.restoreSeries('s1');

    final back = (await repo.byId('s1'))!;
    expect(back.status, SeriesStatus.finished);
    expect([for (final x in back.shots) x.id], ['a', 'b']);
    expect((await repo.watchInProgress().first)!.id, 's2');
  });

  test('restoring the only series in progress leaves it so', () async {
    await repo.saveSeries(series('s1', status: SeriesStatus.inProgress));
    await repo.deleteSeries('s1');
    await repo.saveSeries(series('done'));
    await repo.saveSeries(series('gone', status: SeriesStatus.inProgress));
    await repo.deleteSeries('gone');
    await repo.restoreSeries('s1');
    expect((await repo.watchInProgress().first)!.id, 's1');
  });

  test('two live shots cannot share a seq', () async {
    await expectLater(
      repo.saveSeries(series('s1', shots: [shot('a', 0), shot('b', 0)])),
      throwsArgumentError,
    );
    expect(await repo.byId('s1'), isNull);
  });

  test('a shot of another series is refused', () async {
    await expectLater(
      repo.saveSeries(series('s1', shots: [shot('a', 0, seriesId: 's2')])),
      throwsArgumentError,
    );
  });

  test('shots come back in seq order', () async {
    await repo.saveSeries(series('s1', shots: [shot('b', 1), shot('a', 0)]));
    expect(await liveIds(), ['a', 'b']);
  });

  test('finished are newest shotAt first; in progress is separate', () async {
    await repo.saveSeries(series('old', shotAt: DateTime.utc(2026)));
    await repo.saveSeries(series('new', shotAt: DateTime.utc(2027)));
    await repo.saveSeries(series('open', status: SeriesStatus.inProgress));
    expect(
      [for (final x in await repo.watchFinished().first) x.id],
      ['new', 'old'],
    );
    expect((await repo.watchInProgress().first)!.id, 'open');
  });

  test('watchers see a change to a shot and a finish', () async {
    final seen = <String>[];
    final sub = repo.watchInProgress().listen(
      (x) => seen.add(x == null ? 'none' : '${x.shots.length}'),
    );
    addTearDown(sub.cancel);
    final open = series('s1', status: SeriesStatus.inProgress);
    await pumpEventQueue();
    await repo.saveSeries(open);
    await pumpEventQueue();
    await repo.saveSeries(open.copyWith(shots: [shot('a', 0)]));
    await pumpEventQueue();
    await repo.saveSeries(open.copyWith(status: SeriesStatus.finished));
    await pumpEventQueue();
    expect(seen, ['none', '0', '1', 'none']);
  });

  test('an unknown face id still lists and opens', () async {
    await repo.saveSeries(series('s1', faceId: 'gone@1999'));
    expect((await repo.watchFinished().first).single.faceId, 'gone@1999');
    expect((await repo.byId('s1'))!.faceLabel, 'ICFRA 600 yd');
  });

  test('stored zones are never recomputed', () async {
    // Dead centre, but stored as a 2.
    final odd = shot(
      'a',
      0,
    ).copyWith(xMm: () => 0, yMm: () => 0, computedZone: () => '2');
    await repo.saveSeries(series('s1', shots: [odd]));
    expect((await repo.byId('s1'))!.shots.single.computedZone, '2');
  });
}
