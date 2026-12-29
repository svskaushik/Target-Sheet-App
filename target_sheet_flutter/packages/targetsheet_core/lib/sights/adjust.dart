/// Small changes made by hand to a sight setting or a shot's position.
library;

import '../geometry/coordinate_system.dart';
import '../geometry/distance.dart';

const double _nudgeMoa = 0.1;

/// [moa] changed by [clicks], positive being up or right. Not set counts from 0.
double stepByClicks(double? moa, int clicks, int clicksPerMoa) =>
    (moa ?? 0) + clicks / clicksPerMoa;

/// [from] moved by steps of 0.1 MOA at [distance].
ModelPoint nudged(
  ModelPoint from,
  Distance distance, {
  int right = 0,
  int up = 0,
}) {
  final step = _nudgeMoa * distance.mmPerMoa;
  return ModelPoint(from.xMm + right * step, from.yMm + up * step);
}
