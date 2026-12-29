import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:target_sheet/data/db/database.dart';
import 'package:targetsheet_core/core.dart';

TargetSheetDatabase memoryDatabase() {
  // Each test has its own in-memory database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return TargetSheetDatabase(NativeDatabase.memory());
}

/// A clock the test moves by hand.
class TestClock {
  DateTime time = DateTime.utc(2027, 3, 1, 12);
  DateTime call() => time;
  void advance([Duration by = const Duration(minutes: 1)]) =>
      time = time.add(by);
}

final t0 = DateTime.utc(2027, 2, 1, 9, 30, 15, 123);

Rifle rifle(String id, {String name = 'Tikka', int sortOrder = 0}) => Rifle(
  id: id,
  createdAt: t0,
  updatedAt: t0,
  name: name,
  sortOrder: sortOrder,
);

Ammunition ammunition(String id, {String name = 'RUAG 155'}) =>
    Ammunition(id: id, createdAt: t0, updatedAt: t0, name: name);

SightRecord sightRecord(
  String id, {
  String rifleId = 'r1',
  String? ammunitionId,
  int distanceValue = 600,
  DistanceUnit distanceUnit = DistanceUnit.yd,
  DateTime? recordedAt,
  String? sourceSeriesId,
}) => SightRecord(
  id: id,
  createdAt: t0,
  updatedAt: t0,
  rifleId: rifleId,
  ammunitionId: ammunitionId,
  distanceValue: distanceValue,
  distanceUnit: distanceUnit,
  elevationMoa: 12.25,
  recordedAt: recordedAt ?? t0,
  sourceSeriesId: sourceSeriesId,
);

Shot shot(String id, int seq, {String seriesId = 's1'}) => Shot(
  id: id,
  createdAt: t0,
  updatedAt: t0,
  seriesId: seriesId,
  seq: seq,
  kind: ShotKind.scoring,
  signalledZone: '5',
);

/// Every nullable field empty.
Series series(
  String id, {
  SeriesStatus status = SeriesStatus.finished,
  DateTime? shotAt,
  String faceId = 'icfra-tr-600y@2024',
  String? rifleId,
  String? ammunitionId,
  List<Shot> shots = const [],
}) => Series(
  id: id,
  createdAt: t0,
  updatedAt: t0,
  status: status,
  entryMode: EntryMode.live,
  shotAt: shotAt ?? t0,
  faceId: faceId,
  faceLabel: 'ICFRA 600 yd',
  distanceValue: 600,
  distanceUnit: DistanceUnit.yd,
  targetSystem: TargetSystem.handMarked,
  gaugeMm: 7.82,
  clicksPerMoa: 4,
  convertibleSighters: 2,
  countingShots: 10,
  rifleId: rifleId,
  ammunitionId: ammunitionId,
  shots: shots,
);

/// Every field set. Needs rifle 'r1' and ammunition 'a1'.
Series fullSeries() =>
    series(
      'full',
      rifleId: 'r1',
      ammunitionId: 'a1',
      shots: [
        Shot(
          id: 'f0',
          createdAt: t0,
          updatedAt: t0,
          seriesId: 'full',
          seq: 0,
          kind: ShotKind.extraSighter,
          xMm: -12.345678,
          yMm: 98.7,
          computedZone: '4',
          signalledZone: '5',
          windMoa: -1.25,
          elevMoa: 0,
          call: ShotCall.left,
          excludedFromGroup: true,
          note: 'gust',
          importedJson: '{"v":800}',
        ),
        Shot(
          id: 'f1',
          createdAt: t0,
          updatedAt: t0,
          seriesId: 'full',
          seq: 1,
          kind: ShotKind.sighter,
          computedZone: 'V',
        ),
      ],
    ).copyWith(
      entryMode: EntryMode.after,
      targetSystem: TargetSystem.electronic,
      conversion: () => Conversion.both,
      sightersDone: true,
      currentWindMoa: () => -0.5,
      currentElevMoa: () => 13.75,
      aperture: '1.2',
      location: 'Bisley',
      targetNumber: '42',
      title: 'Queen\'s I',
      notes: 'n',
      conditionsJson: '{"v":1,"flag":3,"future":true}',
      eventId: () => 'e1',
      eventStageId: () => 'es1',
    );
