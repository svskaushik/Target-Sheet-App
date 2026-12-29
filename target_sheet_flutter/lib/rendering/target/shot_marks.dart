import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:targetsheet_core/core.dart';

import 'view_transform.dart';

/// Where and how one shot is drawn.
typedef ShotMark = ({
  Offset centre,
  double diameter,
  bool square,
  String label,
  bool excluded,
  bool latest,
});

/// Marks for the shots that have a position, in the order fired. They are the
/// size of the bullet, but at least [minDiameter] pixels.
List<ShotMark> shotMarks(
  Series series,
  ViewTransform transform, {
  double minDiameter = 14,
}) {
  final labels = shotLabels(series);
  final diameter = math.max(minDiameter, series.gaugeMm * transform.pxPerMm);
  return [
    for (final (i, shot) in series.shots.indexed)
      if (shot.xMm != null && shot.yMm != null)
        (
          centre: transform.toCanvas(ModelPoint(shot.xMm!, shot.yMm!)),
          diameter: diameter,
          // A letter or 'S1' is a sighter; a number or '–' is not.
          square: labels[i] != '–' && int.tryParse(labels[i]) == null,
          label: labels[i],
          excluded: shot.excludedFromGroup,
          latest: i == series.shots.length - 1,
        ),
  ];
}
