import '../model/enums.dart';
import '../model/series.dart';
import '../model/shot.dart';
import 'zones.dart';

List<Shot> _ofKind(Series s, ShotKind kind) => [
  for (final shot in s.shots)
    if (shot.kind == kind) shot,
];

/// Converted sighters, then scoring shots, before the limit is applied.
List<Shot> _eligibleShots(Series s) {
  final sighters = _ofKind(s, ShotKind.sighter);
  // The last sighter of the format must have been fired, so that the first of
  // two can never count alone.
  final allFired =
      s.convertibleSighters > 0 && sighters.length >= s.convertibleSighters;
  return [
    if (allFired)
      ...switch (s.conversion) {
        Conversion.last => [sighters[s.convertibleSighters - 1]],
        Conversion.both => sighters.take(2),
        Conversion.none || null => const <Shot>[],
      },
    ..._ofKind(s, ShotKind.scoring),
  ];
}

List<Shot> countingShots(Series s) =>
    _eligibleShots(s).take(s.countingShots).toList();

/// Same order as `s.shots`; '–' when over the limit.
List<String> shotLabels(Series s) {
  final eligible = _eligibleShots(s);
  var sighters = 0;
  var extras = 0;
  String label(Shot shot) {
    if (shot.kind == ShotKind.extraSighter) return 'S${++extras}';
    final letter = shot.kind == ShotKind.sighter
        ? String.fromCharCode('A'.codeUnitAt(0) + sighters++)
        : null;
    final i = eligible.indexWhere((e) => identical(e, shot));
    // Only an unconverted sighter is not eligible.
    if (i < 0) return letter!;
    return i < s.countingShots ? '${i + 1}' : '–';
  }

  return s.shots.map(label).toList();
}

/// Null when the series is complete.
ShotKind? nextShotKind(Series s) {
  if (!s.sightersDone &&
      _ofKind(s, ShotKind.sighter).length < s.convertibleSighters) {
    return ShotKind.sighter;
  }
  return countingShots(s).length < s.countingShots ? ShotKind.scoring : null;
}

List<Conversion> conversionOptions(Series s) {
  final fired = _ofKind(s, ShotKind.sighter).length;
  return [
    Conversion.none,
    if (s.convertibleSighters > 0 && fired >= s.convertibleSighters) ...[
      Conversion.last,
      if (s.convertibleSighters == 2) Conversion.both,
    ],
  ];
}

/// Totals the awarded zone: signalled if set, otherwise computed.
({int points, int v, int fired}) totalOf(Series s) {
  var points = 0;
  var v = 0;
  final shots = countingShots(s);
  for (final shot in shots) {
    final value = zoneValue((shot.signalledZone ?? shot.computedZone)!);
    points += value.points;
    if (value.isV) v++;
  }
  return (points: points, v: v, fired: shots.length);
}
