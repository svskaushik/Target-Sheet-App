import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

final _time = DateTime.utc(2027, 3, 1);
final _mmPerMoa = const Distance(600, DistanceUnit.yd).mmPerMoa;

/// A shot with its offsets in MOA, as in docs/spec/02-domain-rules.md 6.2.
Shot _shot(
  String id, {
  double? x,
  double? y,
  double? wind,
  double? elev,
  bool excluded = false,
  ShotKind kind = ShotKind.scoring,
}) => Shot(
  id: id,
  createdAt: _time,
  updatedAt: _time,
  seriesId: 'series',
  seq: 0,
  kind: kind,
  xMm: x == null ? null : x * _mmPerMoa,
  yMm: y == null ? null : y * _mmPerMoa,
  windMoa: wind,
  elevMoa: elev,
  excludedFromGroup: excluded,
);

Series _series(List<Shot> shots) => Series(
  id: 'series',
  createdAt: _time,
  updatedAt: _time,
  status: SeriesStatus.inProgress,
  entryMode: EntryMode.live,
  shotAt: _time,
  faceId: 'icfra-tr-600y@2024',
  faceLabel: '600y',
  distanceValue: 600,
  distanceUnit: DistanceUnit.yd,
  targetSystem: TargetSystem.handMarked,
  gaugeMm: 7.82,
  clicksPerMoa: 4,
  convertibleSighters: 2,
  countingShots: 10,
  shots: shots,
);

/// The worked series of 6.2.
final _a = _shot('A', x: 1, y: 1, wind: -1, elev: 12, kind: ShotKind.sighter);
final _b = _shot(
  'B',
  x: 0.5,
  y: -0.25,
  wind: -2,
  elev: 11,
  kind: ShotKind.sighter,
);
final _one = _shot('1', x: 0, y: 0.25, wind: -2.5, elev: 11.25);
final _two = _shot('2', x: -1.5, y: 0, wind: -2.5, elev: 11, excluded: true);
final _three = _shot('3', x: 0.25, y: 0, wind: -2.5, elev: 11);
final _worked = [_a, _b, _one, _two, _three];

Matcher _to4Places(double v) => closeTo(v, 0.00005);

void _expectStats(
  GroupStats? stats, {
  required int shots,
  required double spread,
  required double radius,
  required double height,
  required double width,
}) {
  expect(stats, isNotNull);
  expect(stats!.shots, shots);
  expect(stats.extremeSpreadMoa, _to4Places(spread));
  expect(stats.meanRadiusMoa, _to4Places(radius));
  expect(stats.heightMoa, _to4Places(height));
  expect(stats.widthMoa, _to4Places(width));
}

void _expectAsShotFixture(GroupStats? stats) => _expectStats(
  stats,
  shots: 4,
  spread: 1.3463,
  radius: 0.5478,
  height: 1.25,
  width: 1,
);

void _expectRemovedFixture(GroupStats? stats) => _expectStats(
  stats,
  shots: 4,
  spread: 0.75,
  radius: 0.2617,
  height: 0.25,
  width: 0.75,
);

void main() {
  test('fixture, as shot', () {
    _expectAsShotFixture(groupStats(_series(_worked), GroupView.asShot));
  });

  test('fixture, sight changes removed', () {
    _expectRemovedFixture(
      groupStats(_series(_worked), GroupView.sightChangesRemoved),
    );
  });

  test('sight changes removed does not depend on the reference shot', () {
    for (final last in [_a, _b, _one]) {
      final shots = [..._worked.where((s) => s != last), last];
      _expectRemovedFixture(
        groupStats(_series(shots), GroupView.sightChangesRemoved),
      );
    }
  });

  test('shots without a position are left out', () {
    final series = _series([..._worked, _shot('4', wind: -2.5, elev: 11)]);
    _expectAsShotFixture(groupStats(series, GroupView.asShot));
    _expectRemovedFixture(groupStats(series, GroupView.sightChangesRemoved));
  });

  test('a null sight setting is not zero', () {
    for (final unset in [
      _shot('4', x: 5, y: 5, elev: 11),
      _shot('4', x: 5, y: 5, wind: -2.5),
    ]) {
      final series = _series([..._worked, unset]);
      expect(groupStats(series, GroupView.asShot)!.shots, 5);
      _expectRemovedFixture(groupStats(series, GroupView.sightChangesRemoved));
    }
  });

  test('needs two usable shots', () {
    final series = _series([_a, _two, _shot('4', wind: 0, elev: 11)]);
    for (final view in GroupView.values) {
      expect(groupStats(_series(const []), view), isNull);
      expect(groupStats(series, view), isNull);
    }
  });

  test('two shots are enough', () {
    for (final view in GroupView.values) {
      expect(groupStats(_series([_one, _three]), view)!.shots, 2);
    }
  });
}
