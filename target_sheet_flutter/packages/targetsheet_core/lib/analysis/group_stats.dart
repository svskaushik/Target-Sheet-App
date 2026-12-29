import 'dart:math' as math;

import '../geometry/distance.dart';
import '../model/series.dart';

enum GroupView { asShot, sightChangesRemoved }

final class GroupStats {
  const GroupStats({
    required this.shots,
    required this.extremeSpreadMoa,
    required this.meanRadiusMoa,
    required this.heightMoa,
    required this.widthMoa,
  });

  final int shots;
  final double extremeSpreadMoa, meanRadiusMoa, heightMoa, widthMoa;
}

/// Null below two usable shots.
///
/// A shot is usable if it has a position and is not excluded. With sight changes
/// removed it also needs both sight settings.
GroupStats? groupStats(Series s, GroupView view) {
  final mmPerMoa = Distance(s.distanceValue, s.distanceUnit).mmPerMoa;
  final removed = view == GroupView.sightChangesRemoved;
  // Positions in MOA. A reference setting would move every shot equally and
  // change no statistic, so none is added.
  final points = [
    for (final shot in s.shots)
      if (!shot.excludedFromGroup &&
          shot.xMm != null &&
          shot.yMm != null &&
          (!removed || (shot.windMoa != null && shot.elevMoa != null)))
        (
          x: shot.xMm! / mmPerMoa - (removed ? shot.windMoa! : 0),
          y: shot.yMm! / mmPerMoa - (removed ? shot.elevMoa! : 0),
        ),
  ];
  if (points.length < 2) return null;

  double distance(double dx, double dy) => math.sqrt(dx * dx + dy * dy);
  final xs = points.map((p) => p.x);
  final ys = points.map((p) => p.y);
  final meanX = xs.reduce((a, b) => a + b) / points.length;
  final meanY = ys.reduce((a, b) => a + b) / points.length;

  return GroupStats(
    shots: points.length,
    extremeSpreadMoa: [
      for (final a in points)
        for (final b in points) distance(a.x - b.x, a.y - b.y),
    ].reduce(math.max),
    meanRadiusMoa:
        points
            .map((p) => distance(p.x - meanX, p.y - meanY))
            .reduce((a, b) => a + b) /
        points.length,
    heightMoa: ys.reduce(math.max) - ys.reduce(math.min),
    widthMoa: xs.reduce(math.max) - xs.reduce(math.min),
  );
}
