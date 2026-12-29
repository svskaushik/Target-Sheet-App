import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/state/save_queue.dart';
import 'package:targetsheet_core/core.dart';

import '../data/fakes/fake_repositories.dart';
import 'support.dart';

class FailingSettings extends FakeSettingsRepository {
  @override
  Future<void> save(AppSettings s) async => throw Exception('disk full');
}

void main() {
  late Harness h;

  setUp(() async {
    h = Harness();
    await h.load();
  });

  List<String> labels() => shotLabels(h.open);
  Shot last() => h.open.shots.last;

  /// 02 section 4 fixture: A=V, B=4, then 5, V, 3.
  void logFixture() {
    for (final zone in ['V', '4', '5', 'V', '3']) {
      h.session.logValue(zone);
    }
  }

  group('start', () {
    test('saves a new series with the face, gauge and clicks', () async {
      expect(h.openOrNull, isNull);
      await h.start(rifle: rifle('r1', clicks: 8), ammunitionId: 'a1');

      expect(h.open.status, SeriesStatus.inProgress);
      expect(h.open.entryMode, EntryMode.live);
      expect(h.open.faceId, icfra600);
      expect(h.open.faceLabel, faceById(icfra600)!.label);
      expect(h.open.distanceValue, 600);
      expect(h.open.distanceUnit, DistanceUnit.yd);
      expect(h.open.gaugeMm, 7.82);
      expect(h.open.clicksPerMoa, 8);
      expect(h.open.rifleId, 'r1');
      expect(h.open.ammunitionId, 'a1');
      expect(h.open.shots, isEmpty);
      await h.expectSaved();
    });

    test('a live series starts at the saved elevation and wind zero', () async {
      await h.sights.add(record('s1'));
      await h.start(rifle: rifle('r1'));
      expect(h.open.currentElevMoa, 12.25);
      expect(h.open.currentWindMoa, -0.5);
    });

    test('with no saved setting both are not set', () async {
      await h.start(rifle: rifle('r1'));
      expect(h.open.currentElevMoa, isNull);
      expect(h.open.currentWindMoa, isNull);
    });

    test('a past shoot starts not set', () async {
      await h.sights.add(record('s1'));
      await h.start(mode: EntryMode.after, rifle: rifle('r1'));
      expect(h.open.currentElevMoa, isNull);
      expect(h.open.currentWindMoa, isNull);
      await h.expectSaved();
    });

    test('DCRA electronic takes the gauge from the bullet', () async {
      await h.start(
        faceId: 'dcra-tr-600y@2024',
        system: TargetSystem.electronic,
        rifle: rifle('r1', bulletMm: 6.7),
      );
      expect(h.open.gaugeMm, 6.7);
    });

    test('is refused while another series is in progress', () async {
      await h.start();
      final first = h.open;
      await expectLater(h.start(), throwsStateError);
      expect(h.open, first);
    });

    test('two starts at once make one series', () async {
      final a = h.start();
      final b = h.start();
      await expectLater(Future.wait([a, b]), throwsStateError);
      await h.queue.settle();
      expect((await h.series.watchInProgress().first)!.id, h.open.id);
    });
  });

  group('shots', () {
    test('logShot scores the position with the current setting', () async {
      await h.start();
      h.session.setSight(wind: -1, elev: 12);
      final shot = h.session.logShot(const ModelPoint(0, 0))!;

      expect(shot.kind, ShotKind.sighter);
      expect(shot.computedZone, 'V');
      expect(shot.signalledZone, isNull);
      expect((shot.windMoa, shot.elevMoa), (-1, 12));
      expect(h.open.shots, [shot]);
      await h.expectSaved();
    });

    test('logValue stores the value and no position', () async {
      await h.start();
      h.session.logValue('4');
      expect(last().signalledZone, '4');
      expect((last().xMm, last().yMm, last().computedZone), (null, null, null));
      await h.expectSaved();
    });

    test('a live series takes None at the first scoring shot', () async {
      await h.start(convertibleSighters: 1);
      h.session.logValue('V');
      expect(h.open.conversion, isNull);
      expect(h.open.sightersDone, isFalse);
      h.session.logValue('5');
      expect(h.open.conversion, Conversion.none);
      expect(h.open.sightersDone, isTrue);
    });

    test('a past shoot leaves the choice open', () async {
      await h.start(mode: EntryMode.after);
      logFixture();
      expect(h.open.conversion, isNull);
      expect(h.open.sightersDone, isTrue);
    });

    test('a complete series logs only extra sighters', () async {
      await h.start(countingShots: 1, convertibleSighters: 0);
      h.session.logValue('5');
      expect(h.session.logValue('4'), isNull);
      expect(h.session.logShot(const ModelPoint(0, 0)), isNull);
      expect(h.open.shots, hasLength(1));
      h.session.logValue('3', extraSighter: true);
      expect(last().kind, ShotKind.extraSighter);
      h.session.logShot(const ModelPoint(0, 0), extraSighter: true);
      expect(labels(), ['1', 'S1', 'S2']);
      await h.expectSaved();
    });

    test('updateShot recomputes only when the shot moves', () async {
      await h.start();
      h.session.logShot(const ModelPoint(0, 0));
      h.session.updateShot(last().copyWith(signalledZone: () => '3'));
      expect((last().computedZone, last().signalledZone), ('V', '3'));
      h.session.updateShot(
        last().copyWith(xMm: () => 5000, computedZone: () => 'V'),
      );
      expect((last().computedZone, last().signalledZone), ('M', '3'));
      h.session.updateShot(withCall(last(), ShotCall.bad));
      expect(last().excludedFromGroup, isTrue);
      await h.expectSaved();
    });

    test('updateShot refuses a shot with no position and no value', () async {
      await h.start();
      h.session.logValue('5');
      final shot = last();
      expect(
        () => h.session.updateShot(shot.copyWith(signalledZone: () => null)),
        throwsArgumentError,
      );
      expect(last(), shot);
    });

    test('deleteShot closes the gap', () async {
      await h.start(convertibleSighters: 0);
      for (final zone in ['5', '4', '3']) {
        h.session.logValue(zone);
      }
      h.session.deleteShot(h.open.shots[1].id);
      expect([for (final s in h.open.shots) s.seq], [0, 1]);
      expect(labels(), ['1', '2']);
      await h.expectSaved();
    });

    test('deleting a sighter offers the choice again', () async {
      await h.start();
      logFixture();
      h.session.setConversion(Conversion.both);
      h.session.deleteShot(h.open.shots.first.id);

      expect(h.open.conversion, isNull);
      expect(
        [for (final s in h.open.shots) s.kind],
        [
          ShotKind.sighter,
          ShotKind.scoring,
          ShotKind.scoring,
          ShotKind.scoring,
        ],
      );
      expect(conversionOptions(h.open), [Conversion.none]);
      expect(h.open.sightersDone, isTrue);
      await h.expectSaved();
    });

    test('deleting a scoring shot keeps the conversion', () async {
      await h.start();
      logFixture();
      h.session.setConversion(Conversion.last);
      h.session.deleteShot(last().id);
      expect(h.open.conversion, Conversion.last);
    });
  });

  group('sight, conversion and sighters', () {
    test('setSight sets and clears, for the next shot', () async {
      await h.start();
      h.session.setSight(wind: 1.5, elev: 11);
      await h.expectSaved();
      h.session.setSight(wind: null, elev: 11.25);
      expect((h.open.currentWindMoa, h.open.currentElevMoa), (null, 11.25));
      await h.expectSaved();
    });

    test('setConversion gives the fixture totals', () async {
      await h.start();
      logFixture();
      h.session.setConversion(Conversion.both);
      expect(totalOf(h.open), (points: 22, v: 2, fired: 5));
      await h.expectSaved();
      h.session.setConversion(Conversion.last);
      expect(totalOf(h.open), (points: 17, v: 1, fired: 4));
      await h.expectSaved();
    });

    test('setConversion refuses a choice that is not offered', () async {
      await h.start();
      h.session.logValue('V');
      expect(
        () => h.session.setConversion(Conversion.last),
        throwsArgumentError,
      );
      expect(h.open.conversion, isNull);
    });

    test('skipSighters makes the next shot count', () async {
      await h.start();
      h.session.skipSighters();
      expect(h.open.sightersDone, isTrue);
      await h.expectSaved();
      h.session.logValue('5');
      expect(last().kind, ShotKind.scoring);
    });
  });

  group('undo and redo', () {
    test('walk back and forward, saving each time', () async {
      await h.start();
      expect((h.session.canUndo, h.session.canRedo), (false, false));
      h.session.logValue('V');
      h.session.logValue('4');
      final both = h.open;

      h.session.undo();
      expect(h.open.shots, hasLength(1));
      await h.expectSaved();
      h.session.redo();
      expect(h.open, both);
      await h.expectSaved();
      h.session.undo();
      h.session.undo();
      expect(h.open.shots, isEmpty);
      expect(h.session.canUndo, isFalse);
      await h.expectSaved();
      h.session.undo();
      expect(h.open.shots, isEmpty);
    });

    test('undo brings back a deleted shot', () async {
      await h.start();
      h.session.logValue('V');
      final shot = last();
      h.session.deleteShot(shot.id);
      h.session.undo();
      expect(h.open.shots, [shot]);
      await h.expectSaved();
    });

    test('a new action clears redo', () async {
      await h.start();
      h.session.logValue('V');
      h.session.undo();
      h.session.logValue('5');
      expect(h.session.canRedo, isFalse);
    });
  });

  group('details and face', () {
    test('updateDetails saves every field and can be undone', () async {
      await h.start(rifle: rifle('r1'));
      final before = h.open;
      final shotAt = DateTime.utc(2027, 1, 5, 10);
      await h.session.updateDetails(
        shotAt: shotAt,
        title: 'League',
        location: 'Bisley',
        targetNumber: '14',
        aperture: '1.1',
        notes: 'gusty',
        conditionsJson: '{"v":1,"flag":2}',
        rifle: () => rifle('r2', clicks: 8, bulletMm: 6.7),
        ammunitionId: () => 'a2',
        countingShots: 7,
        convertibleSighters: 1,
      );

      expect(h.open.shotAt, shotAt);
      expect(h.open.title, 'League');
      expect(h.open.location, 'Bisley');
      expect(h.open.targetNumber, '14');
      expect(h.open.aperture, '1.1');
      expect(h.open.notes, 'gusty');
      expect(h.open.conditionsJson, '{"v":1,"flag":2}');
      expect((h.open.rifleId, h.open.ammunitionId), ('r2', 'a2'));
      expect((h.open.clicksPerMoa, h.open.gaugeMm), (8, 7.82));
      expect((h.open.countingShots, h.open.convertibleSighters), (7, 1));
      await h.expectSaved();
      h.session.undo();
      expect(h.open, before);
    });

    test('removing the rifle keeps the clicks', () async {
      await h.start(rifle: rifle('r1', clicks: 8));
      await h.session.updateDetails(rifle: () => null);
      expect((h.open.rifleId, h.open.clicksPerMoa), (null, 8));
    });

    test('a new target system updates gauge and computed values', () async {
      await h.rifles.save(rifle('r1', bulletMm: 6.7));
      await h.start(faceId: 'dcra-tr-300y@2024', rifle: rifle('r1'));
      // On the V limit at gauge 7.82, outside it at 6.7 (02 section 3.1).
      h.session.logShot(const ModelPoint(38.835, 0));
      h.session.updateShot(last().copyWith(signalledZone: () => 'V'));
      expect(last().computedZone, 'V');

      await h.session.updateDetails(targetSystem: TargetSystem.electronic);
      expect(h.open.gaugeMm, 6.7);
      expect((last().computedZone, last().signalledZone), ('5', 'V'));
      await h.expectSaved();
    });

    test('sighters cannot go below those fired', () async {
      await h.start();
      logFixture();
      await expectLater(
        h.session.updateDetails(convertibleSighters: 1),
        throwsArgumentError,
      );
      expect(h.open.convertibleSighters, 2);
    });

    test('a choice the new format does not offer is cleared', () async {
      await h.start(convertibleSighters: 1);
      h.session.logValue('V');
      h.session.setConversion(Conversion.last);
      await h.session.updateDetails(convertibleSighters: 2);
      expect(h.open.conversion, isNull);
    });

    test('changeFace recomputes computed values only', () async {
      await h.start();
      h.session.logShot(const ModelPoint(150, 0));
      h.session.updateShot(last().copyWith(signalledZone: () => '5'));
      h.session.logValue('4');
      final before = h.open;
      const face = 'icfra-tr-300y@2024';

      await h.session.changeFace(face);
      expect(h.open.faceId, face);
      expect(h.open.faceLabel, faceById(face)!.label);
      expect(h.open.distanceValue, 300);
      expect(h.open.shots.first.computedZone, '3');
      expect(h.open.shots.first.signalledZone, '5');
      expect(h.open.shots.last, before.shots.last);
      await h.expectSaved();
    });

    test('changeFace to another body takes its gauge', () async {
      await h.rifles.save(rifle('r1', bulletMm: 6.7));
      await h.start(
        faceId: 'dcra-tr-600y@2024',
        system: TargetSystem.electronic,
        rifle: rifle('r1', bulletMm: 6.7),
      );
      await h.session.changeFace(icfra600);
      expect(h.open.gaugeMm, 7.82);
    });

    test('changeFace refuses an unknown face', () async {
      await h.start();
      await expectLater(h.session.changeFace('nope'), throwsArgumentError);
      expect(h.open.faceId, icfra600);
    });
  });

  group('finish, discard and edit', () {
    test('finish saves it finished and closes it', () async {
      await h.start();
      logFixture();
      final id = h.open.id;
      h.session.finish();

      expect(h.openOrNull, isNull);
      final saved = await h.stored(id);
      expect(saved!.status, SeriesStatus.finished);
      expect(saved.shots, hasLength(5));
      expect((h.session.canUndo, h.session.canRedo), (false, false));
      h.session.undo();
      expect(h.openOrNull, isNull);
      expect((await h.stored(id))!.status, SeriesStatus.finished);
    });

    test('finish counts each series once towards the next export', () async {
      await h.start();
      final id = h.open.id;
      await h.session.finish();
      expect(await h.sinceExport(), 1);

      await h.session.openForEdit(id);
      h.session.logValue('5');
      await h.session.closeEdit();
      expect(await h.sinceExport(), 1);

      await h.start();
      h.session.discard();
      await h.queue.settle();
      expect(await h.sinceExport(), 1);

      await h.start();
      await h.session.finish();
      expect(await h.sinceExport(), 2);
    });

    test('a settings failure does not undo or block the finish', () async {
      h = Harness(settings: FailingSettings());
      await h.load();
      await h.start();
      final id = h.open.id;
      await h.session.finish();

      expect(h.openOrNull, isNull);
      expect((await h.stored(id))!.status, SeriesStatus.finished);
      expect(h.saveState, SaveState.saved);
    });

    test('discard deletes it, and it can be restored', () async {
      await h.start();
      h.session.logValue('V');
      final id = h.open.id;
      h.session.discard();

      expect(h.openOrNull, isNull);
      expect((await h.stored(id))!.deletedAt, isNotNull);
      await h.series.restoreSeries(id);
      expect((await h.series.byId(id))!.shots, hasLength(1));
    });

    test('editing a finished series leaves the open one untouched', () async {
      await h.start();
      h.session.logValue('5');
      final doneId = h.open.id;
      h.session.finish();
      await h.start();
      h.session.logValue('4');
      final current = (await h.stored())!;

      await h.session.openForEdit(doneId);
      expect(h.open.id, doneId);
      expect(h.session.canUndo, isFalse);
      h.session.logValue('3');
      expect(h.open.status, SeriesStatus.finished);
      await h.expectSaved();
      expect(() => h.session.finish(), throwsStateError);
      expect(() => h.session.discard(), throwsStateError);
      h.session.undo();
      expect(h.open.status, SeriesStatus.finished);
      expect(await h.series.byId(current.id), current);

      await h.session.closeEdit();
      expect(h.open, current);
      expect(h.session.canUndo, isFalse);
    });

    test('closeEdit does nothing to the series in progress', () async {
      await h.start();
      h.session.logValue('5');
      await h.session.closeEdit();
      expect(h.session.canUndo, isTrue);
    });

    test('start while editing is refused if one is in progress', () async {
      await h.start();
      final doneId = h.open.id;
      h.session.finish();
      await h.start();
      await h.session.openForEdit(doneId);
      await expectLater(h.start(), throwsStateError);
    });

    test('openForEdit refuses a missing or deleted series', () async {
      await expectLater(h.session.openForEdit('nope'), throwsStateError);
      await h.start();
      final id = h.open.id;
      h.session.discard();
      await expectLater(h.session.openForEdit(id), throwsStateError);
      expect(h.openOrNull, isNull);
    });
  });

  test('a restart resumes the series with an empty history', () async {
    await h.start();
    h.session.setSight(wind: 1, elev: 12);
    h.session.logValue('V');
    final saved = await h.stored();

    final again = Harness(series: h.series);
    await again.load();
    expect(again.open, saved);
    expect(again.session.canUndo, isFalse);
  });
}
