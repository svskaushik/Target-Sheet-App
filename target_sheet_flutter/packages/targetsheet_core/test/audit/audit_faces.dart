/// Which rulebook column belongs to each of the 35 face ids of 02 section 2.2.
library;

import 'package:targetsheet_core/core.dart';

import 'rulebook_tables.dart';

export 'rulebook_tables.dart';

class AuditFace {
  const AuditFace(
    this.id,
    this.body,
    this.distance,
    this.table,
    this.frameWidthMm,
    this.frameHeightMm,
  );

  final String id;
  final RuleBody body;
  final Distance distance;
  final Table table;
  final double frameWidthMm, frameHeightMm;
}

AuditFace _face(RuleBody body, int value, DistanceUnit unit, Table table) {
  final (prefix, edition) = switch (body) {
    RuleBody.nraUk => ('nrauk', '2025'),
    RuleBody.icfra => ('icfra', '2024'),
    RuleBody.dcra => ('dcra', '2024'),
  };
  final suffix = unit == DistanceUnit.yd ? 'y' : 'm';
  // DCRA: the hit area is the frame less a 1 in border all round (note 3).
  // ICFRA 400 yd: D1.2 allows a 4 ft or 6 ft frame; 02 section 2.3 takes 6 ft.
  final (double width, double height) = body == RuleBody.dcra
      ? ((table.frameW! - 2) * 25.4, (table.frameH! - 2) * 25.4)
      : (table.frameW ?? 1800, table.frameH ?? 1800);
  return AuditFace(
    '$prefix-tr-$value$suffix@$edition',
    body,
    Distance(value, unit),
    table,
    width,
    height,
  );
}

const _yd = DistanceUnit.yd;
const _m = DistanceUnit.m;

final List<AuditFace> auditFaces = [
  for (final d in [300, 500, 600])
    _face(RuleBody.nraUk, d, _yd, nraUkTr['${d}y']!),
  for (final d in [800, 900, 1000])
    _face(RuleBody.nraUk, d, _yd, nraUkTr['long']!),
  for (final d in [300, 400, 500, 600])
    _face(RuleBody.icfra, d, _yd, icfraTr['${d}y']!),
  // D3 footnote: the 600 m column is also the 700 yd target.
  _face(RuleBody.icfra, 700, _yd, icfraTr['600m']!),
  for (final d in [800, 900, 1000])
    _face(RuleBody.icfra, d, _yd, icfraTr['long']!),
  for (final d in [300, 400, 500, 600])
    _face(RuleBody.icfra, d, _m, icfraTr['${d}m']!),
  for (final d in [700, 800, 900])
    _face(RuleBody.icfra, d, _m, icfraTr['long']!),
  for (final d in [300, 400, 500, 600])
    _face(RuleBody.dcra, d, _yd, dcra['${d}y']!),
  for (final d in [800, 900, 1000])
    _face(RuleBody.dcra, d, _yd, dcra['longYards']!),
  for (final d in [300, 400, 500, 600])
    _face(RuleBody.dcra, d, _m, dcra['${d}m']!),
  for (final d in [700, 800, 900])
    _face(RuleBody.dcra, d, _m, dcra['longMetres']!),
];
