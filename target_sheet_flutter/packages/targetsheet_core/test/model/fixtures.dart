import 'package:targetsheet_core/core.dart';

final t = DateTime.utc(2027, 3, 1, 18);
final later = DateTime.utc(2027, 3, 2);

/// Every nullable field set.
Shot fullShot() => Shot(
  id: 'shot',
  createdAt: t,
  updatedAt: t,
  deletedAt: t,
  seriesId: 'series',
  seq: 0,
  kind: ShotKind.scoring,
  xMm: 1,
  yMm: 2,
  computedZone: '5',
  signalledZone: 'V',
  windMoa: -2.5,
  elevMoa: 11,
  call: ShotCall.good,
  excludedFromGroup: true,
  note: 'n',
  importedJson: '{}',
);

Series fullSeries() => Series(
  id: 'series',
  createdAt: t,
  updatedAt: t,
  deletedAt: t,
  status: SeriesStatus.finished,
  entryMode: EntryMode.after,
  shotAt: t,
  faceId: 'icfra-tr-600y@2024',
  faceLabel: '600y',
  distanceValue: 600,
  distanceUnit: DistanceUnit.yd,
  targetSystem: TargetSystem.electronic,
  gaugeMm: 7.82,
  clicksPerMoa: 4,
  convertibleSighters: 2,
  countingShots: 10,
  conversion: Conversion.both,
  sightersDone: true,
  rifleId: 'rifle',
  ammunitionId: 'ammo',
  currentWindMoa: -1,
  currentElevMoa: 12,
  aperture: 'a',
  location: 'l',
  targetNumber: '7',
  title: 'x',
  notes: 'y',
  conditionsJson: '{"v":1,"flag":3}',
  eventId: 'event',
  eventStageId: 'stage',
  shots: [fullShot()],
);

Rifle fullRifle() => Rifle(
  id: 'rifle',
  createdAt: t,
  updatedAt: t,
  deletedAt: t,
  name: 'My rifle',
);

Ammunition fullAmmunition() => Ammunition(
  id: 'ammo',
  createdAt: t,
  updatedAt: t,
  deletedAt: t,
  name: '155',
);

SightRecord fullSightRecord() => SightRecord(
  id: 'record',
  createdAt: t,
  updatedAt: t,
  deletedAt: t,
  rifleId: 'rifle',
  ammunitionId: 'ammo',
  distanceValue: 600,
  distanceUnit: DistanceUnit.yd,
  elevationMoa: 32.5,
  sourceSeriesId: 'series',
  recordedAt: t,
);
