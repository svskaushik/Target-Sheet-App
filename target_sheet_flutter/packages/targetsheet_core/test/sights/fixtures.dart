import 'package:targetsheet_core/core.dart';

/// mm per MOA at 600 yd (docs/spec/02-domain-rules.md section 1).
const mm600y = 159.59291;

final _t = DateTime.utc(2027, 3, 1, 18);

/// A shot with its position given in MOA at 600 yd.
Shot shot({
  double? x = 0,
  double? y = 0,
  double? wind = 0,
  double? elev = 0,
  bool excluded = false,
  ShotKind kind = ShotKind.scoring,
  int seq = 0,
}) => Shot(
  id: 'shot$seq',
  createdAt: _t,
  updatedAt: _t,
  seriesId: 'series',
  seq: seq,
  kind: kind,
  xMm: x == null ? null : x * mm600y,
  yMm: y == null ? null : y * mm600y,
  windMoa: wind,
  elevMoa: elev,
  excludedFromGroup: excluded,
);

Series series(
  List<Shot> shots, {
  int convertibleSighters = 2,
  int countingShots = 10,
  int clicksPerMoa = 4,
  double? currentWindMoa,
  double? currentElevMoa,
}) => Series(
  id: 'series',
  createdAt: _t,
  updatedAt: _t,
  status: SeriesStatus.inProgress,
  entryMode: EntryMode.live,
  shotAt: _t,
  faceId: 'icfra-tr-600y@2024',
  faceLabel: '600y',
  distanceValue: 600,
  distanceUnit: DistanceUnit.yd,
  targetSystem: TargetSystem.handMarked,
  gaugeMm: 7.82,
  clicksPerMoa: clicksPerMoa,
  convertibleSighters: convertibleSighters,
  countingShots: countingShots,
  currentWindMoa: currentWindMoa,
  currentElevMoa: currentElevMoa,
  shots: [for (final (i, s) in shots.indexed) s.copyWith(seq: i)],
);

/// The worked series, docs/spec/02-domain-rules.md section 6.2: A, B, 1, 2, 3.
List<Shot> workedShots() => [
  shot(wind: -1, elev: 12, x: 1.0, y: 1.0, kind: ShotKind.sighter),
  shot(wind: -2, elev: 11, x: 0.5, y: -0.25, kind: ShotKind.sighter),
  shot(wind: -2.5, elev: 11.25, x: 0, y: 0.25),
  shot(wind: -2.5, elev: 11, x: -1.5, y: 0, excluded: true),
  shot(wind: -2.5, elev: 11, x: 0.25, y: 0),
];
