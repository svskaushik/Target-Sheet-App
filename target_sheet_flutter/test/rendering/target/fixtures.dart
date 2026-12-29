import 'package:targetsheet_core/core.dart';

final DateTime _t = DateTime.utc(2026);

TargetFace face(String id) => faceById(id)!;

Shot shot(
  String id, {
  ShotKind kind = ShotKind.scoring,
  double? x = 0,
  double? y = 0,
  bool excluded = false,
}) => Shot(
  id: id,
  createdAt: _t,
  updatedAt: _t,
  seriesId: 'series',
  seq: 0,
  kind: kind,
  xMm: x,
  yMm: y,
  excludedFromGroup: excluded,
);

Series series(
  TargetFace face,
  List<Shot> shots, {
  Conversion? conversion,
  int countingShots = 10,
}) => Series(
  id: 'series',
  createdAt: _t,
  updatedAt: _t,
  status: SeriesStatus.inProgress,
  entryMode: EntryMode.live,
  shotAt: _t,
  faceId: face.id,
  faceLabel: face.label,
  distanceValue: face.distance.value,
  distanceUnit: face.distance.unit,
  targetSystem: TargetSystem.handMarked,
  gaugeMm: defaultGaugeMm(face.body, TargetSystem.handMarked),
  clicksPerMoa: 4,
  convertibleSighters: 2,
  countingShots: countingShots,
  conversion: conversion,
  shots: shots,
);

/// Two sighters and ten shots, placed in MOA so they suit every face.
Series twoAndTen(TargetFace face, {double spread = 1}) {
  final moa = face.distance.mmPerMoa;
  const places = [
    (-1.8, 1.4),
    (1.2, -0.9),
    (0.1, 0.2),
    (0.4, 0.3),
    (-0.2, 0.1),
    (0.2, -0.3),
    (-0.4, -0.1),
    (0.3, 0.1),
    (0.0, 0.4),
    (-0.1, -0.4),
    (0.5, -0.2),
    (1.6, 1.1),
  ];
  return series(face, [
    for (final (i, (x, y)) in places.indexed)
      shot(
        'shot$i',
        kind: i < 2 ? ShotKind.sighter : ShotKind.scoring,
        x: x * spread * moa,
        y: y * spread * moa,
        excluded: i == 11,
      ),
  ]);
}
