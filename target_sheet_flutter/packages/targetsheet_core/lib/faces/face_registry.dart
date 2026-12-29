/// The v1.0 target faces (docs/spec/02-domain-rules.md section 2).
/// Published editions are never edited: a rule change adds a new edition.
library;

import '../geometry/distance.dart';
import 'target_face.dart';

/// Null when the id is unknown.
TargetFace? faceById(String id) {
  for (final face in _faces) {
    if (face.id == id) return face;
  }
  return null;
}

List<TargetFace> currentFaces({RuleBody? body, DistanceUnit? unit}) => [
  for (final face in _faces)
    if ((body == null || face.body == body) &&
        (unit == null || face.distance.unit == unit))
      face,
];

/// What all the faces of one body share.
typedef _Book = ({
  RuleBody body,
  String idPrefix,
  String label,
  String edition,
  DateTime validFrom,
  String ruleSource,
  double mmPerUnit,
});

final _Book _nraUk = (
  body: RuleBody.nraUk,
  idPrefix: 'nrauk',
  label: 'NRA UK',
  edition: '2025',
  validFrom: DateTime.utc(2025),
  ruleSource: 'NRA UK Handbook 2026, Appendix V',
  mmPerUnit: 1,
);

final _Book _icfra = (
  body: RuleBody.icfra,
  idPrefix: 'icfra',
  label: 'ICFRA / NRAA',
  edition: '2024',
  validFrom: DateTime.utc(2024),
  ruleSource: 'ICFRA TR Technical Rules 2024, Annex T/D',
  mmPerUnit: 1,
);

/// DCRA publishes inches.
final _Book _dcra = (
  body: RuleBody.dcra,
  idPrefix: 'dcra',
  label: 'DCRA',
  edition: '2024',
  validFrom: DateTime.utc(2024),
  ruleSource: 'DCRA Rulebook 2024, rule 3.01',
  mmPerUnit: 25.4,
);

/// Width and height in mm.
typedef _Frame = (double, double);

const _Frame _nraShort = (900, 920);
const _Frame _nraMid = (1778, 1524);
const _Frame _nraLong = (2997, 1778);
const _Frame _icfraShort = (1200, 1200);
const _Frame _icfraMid = (1800, 1800);
const _Frame _icfraLong = (2400, 1800);
const _Frame _dcraShort = (1168.4, 1168.4);
const _Frame _dcraMid = (1778, 1778);
const _Frame _dcraLong = (2387.6, 1778);

const _yd = DistanceUnit.yd;
const _m = DistanceUnit.m;

/// One face per distance. [published] holds the diameters of the aiming mark,
/// V, 5, 4, 3 and 2 in the body's own unit.
List<TargetFace> _rows(
  _Book book,
  DistanceUnit unit,
  List<int> distances,
  _Frame frame,
  List<double> published,
) {
  final mm = [for (final d in published) d * book.mmPerUnit];
  final (width, height) = frame;
  final suffix = unit == _yd ? 'y' : 'm';
  final zones = List<Zone>.unmodifiable([
    Zone(key: 'V', points: 5, tally: Tally.v, diameterMm: mm[1]),
    Zone(key: '5', points: 5, tally: Tally.none, diameterMm: mm[2]),
    Zone(key: '4', points: 4, tally: Tally.none, diameterMm: mm[3]),
    Zone(key: '3', points: 3, tally: Tally.none, diameterMm: mm[4]),
    Zone(key: '2', points: 2, tally: Tally.none, diameterMm: mm[5]),
  ]);
  return [
    for (final value in distances)
      TargetFace(
        id: '${book.idPrefix}-tr-$value$suffix@${book.edition}',
        body: book.body,
        distance: Distance(value, unit),
        edition: book.edition,
        label: '${book.label} $value$suffix',
        ruleSource: book.ruleSource,
        validFrom: book.validFrom,
        aimMm: mm[0],
        frameWidthMm: width,
        frameHeightMm: height,
        zones: zones,
      ),
  ];
}

final List<TargetFace> _faces = [
  ..._rows(_nraUk, _yd, [300], _nraShort, [560, 78, 130, 260, 390, 560]),
  ..._rows(_nraUk, _yd, [500], _nraMid, [990, 150, 250, 660, 990, 1320]),
  ..._rows(_nraUk, _yd, [600], _nraMid, [990, 192, 320, 660, 990, 1320]),
  ..._rows(
    _nraUk,
    _yd,
    [800, 900, 1000],
    _nraLong,
    [1120, 351, 585, 1120, 1830, 2440],
  ),

  ..._rows(_icfra, _yd, [300], _icfraShort, [560, 65, 130, 260, 390, 560]),
  ..._rows(_icfra, _yd, [400], _icfraMid, [745, 85, 175, 350, 520, 745]),
  ..._rows(_icfra, _yd, [500], _icfraMid, [915, 130, 260, 600, 915, 1320]),
  ..._rows(_icfra, _yd, [600], _icfraMid, [915, 145, 290, 600, 915, 1320]),
  ..._rows(_icfra, _yd, [700], _icfraMid, [1000, 160, 320, 660, 1000, 1320]),
  ..._rows(
    _icfra,
    _yd,
    [800, 900, 1000],
    _icfraLong,
    [1120, 255, 510, 815, 1120, 1830],
  ),
  ..._rows(_icfra, _m, [300], _icfraShort, [600, 70, 140, 280, 420, 600]),
  ..._rows(_icfra, _m, [400], _icfraMid, [800, 95, 185, 375, 560, 800]),
  ..._rows(_icfra, _m, [500], _icfraMid, [1000, 145, 290, 660, 1000, 1320]),
  ..._rows(_icfra, _m, [600], _icfraMid, [1000, 160, 320, 660, 1000, 1320]),
  ..._rows(
    _icfra,
    _m,
    [700, 800, 900],
    _icfraLong,
    [1120, 255, 510, 815, 1120, 1830],
  ),

  ..._rows(_dcra, _yd, [300], _dcraShort, [22, 2.75, 5.5, 11, 16.5, 22]),
  ..._rows(_dcra, _yd, [400], _dcraMid, [30, 4, 8, 15.25, 22.25, 30]),
  ..._rows(_dcra, _yd, [500], _dcraMid, [39, 5.25, 10.5, 26, 39, 52]),
  ..._rows(_dcra, _yd, [600], _dcraMid, [39, 6.5, 13, 26, 39, 52]),
  ..._rows(_dcra, _yd, [800, 900, 1000], _dcraLong, [48, 12, 24, 48, 72, 96]),
  ..._rows(_dcra, _m, [300], _dcraShort, [22, 3.125, 6.25, 11.25, 16.5, 22]),
  ..._rows(_dcra, _m, [400], _dcraMid, [30, 4.125, 8.25, 15.25, 22.25, 30]),
  ..._rows(_dcra, _m, [500], _dcraMid, [39, 5.875, 11.75, 26, 39, 52]),
  ..._rows(_dcra, _m, [600], _dcraMid, [39, 7.25, 14.5, 26, 39, 52]),
  ..._rows(_dcra, _m, [700, 800, 900], _dcraLong, [48, 12, 24, 48, 72, 96]),
];
