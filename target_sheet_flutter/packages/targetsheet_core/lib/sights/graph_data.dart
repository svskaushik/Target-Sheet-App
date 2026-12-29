import 'dart:math' as math;

import '../geometry/distance.dart';
import '../model/enums.dart';
import '../model/series.dart';
import '../scoring/series_scoring.dart';
import 'sights.dart';

enum GraphAxis { elevation, wind }

final class GraphPoint {
  const GraphPoint({
    required this.slot,
    required this.label,
    required this.valueMoa,
    required this.joined,
  });

  final int slot;
  final String label;
  final double valueMoa;
  final bool joined;
}

final class GraphData {
  const GraphData({
    required this.points,
    required this.meanMoa,
    required this.centreMoa,
    required this.slots,
  });

  final List<GraphPoint> points;
  final double? meanMoa;
  final double centreMoa;
  final int slots;
}

/// Corrected values of [s] on one axis. A point's slot is its shot's index.
GraphData graphData(Series s, GraphAxis axis) {
  final mmPerMoa = Distance(s.distanceValue, s.distanceUnit).mmPerMoa;
  final labels = shotLabels(s);
  final points = <GraphPoint>[];
  for (final (i, shot) in s.shots.indexed) {
    final corrected = correctedOf(shot, mmPerMoa);
    if (corrected == null) continue;
    points.add(
      GraphPoint(
        slot: i,
        label: labels[i],
        valueMoa: axis == GraphAxis.wind ? corrected.wind : corrected.elev,
        joined: !shot.excludedFromGroup,
      ),
    );
  }
  final included = [
    for (final p in points)
      if (p.joined) p.valueMoa,
  ];
  // With every shot excluded, the first one keeps the points in view.
  final first = included.firstOrNull ?? points.firstOrNull?.valueMoa ?? 0;
  final extras = s.shots.where((s) => s.kind == ShotKind.extraSighter).length;
  return GraphData(
    points: points,
    meanMoa: included.isEmpty
        ? null
        : included.reduce((a, b) => a + b) / included.length,
    centreMoa: first.roundToDouble(),
    slots: math.max(
      s.convertibleSighters + s.countingShots + extras,
      s.shots.length,
    ),
  );
}

/// Offset from the graph's centre. Elevation: value − centre, down is +.
/// Wind: centre − value, right is +.
double graphOffsetMoa(GraphAxis axis, double valueMoa, double centreMoa) =>
    switch (axis) {
      GraphAxis.elevation => valueMoa - centreMoa,
      GraphAxis.wind => centreMoa - valueMoa,
    };
