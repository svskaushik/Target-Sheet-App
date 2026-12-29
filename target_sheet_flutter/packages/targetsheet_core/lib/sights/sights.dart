/// Sight values are MOA: wind + is right, elevation + is up.
library;

import '../geometry/distance.dart';
import '../model/series.dart';
import '../model/shot.dart';

/// Rounds halves away from zero.
double snapToClicks(double moa, int clicksPerMoa) =>
    (moa * clicksPerMoa).round() / clicksPerMoa;

/// The setting that would have centred [s]. Null without a position and both
/// settings.
({double wind, double elev})? correctedOf(Shot s, double mmPerMoa) {
  final x = s.xMm, y = s.yMm, wind = s.windMoa, elev = s.elevMoa;
  if (x == null || y == null || wind == null || elev == null) return null;
  return (wind: wind - x / mmPerMoa, elev: elev - y / mmPerMoa);
}

/// The mean corrected setting of the included shots, or null below two.
({double wind, double elev, double rawWind, double rawElev, int shots})?
suggestedSetting(Series s) {
  final mmPerMoa = Distance(s.distanceValue, s.distanceUnit).mmPerMoa;
  final included = [
    for (final shot in s.shots)
      if (!shot.excludedFromGroup) ?correctedOf(shot, mmPerMoa),
  ];
  if (included.length < 2) return null;
  var wind = 0.0, elev = 0.0;
  for (final c in included) {
    wind += c.wind;
    elev += c.elev;
  }
  wind /= included.length;
  elev /= included.length;
  return (
    wind: snapToClicks(wind, s.clicksPerMoa),
    elev: snapToClicks(elev, s.clicksPerMoa),
    rawWind: wind,
    rawElev: elev,
    shots: included.length,
  );
}
