import 'dart:math' as math;

/// Immutable model-space point.
/// Origin = target centre; x = right (windage); y = UP (elevation); unit = mm.
/// Screen coordinates use y = DOWN; convert only at the boundary.
final class ModelPoint {
  const ModelPoint(this.xMm, this.yMm);

  final double xMm;
  final double yMm;

  static const ModelPoint zero = ModelPoint(0, 0);

  double get magnitude => math.sqrt(xMm * xMm + yMm * yMm);

  double distanceTo(ModelPoint other) {
    final dx = xMm - other.xMm;
    final dy = yMm - other.yMm;
    return math.sqrt(dx * dx + dy * dy);
  }

  ModelPoint operator +(ModelPoint other) =>
      ModelPoint(xMm + other.xMm, yMm + other.yMm);

  ModelPoint operator -(ModelPoint other) =>
      ModelPoint(xMm - other.xMm, yMm - other.yMm);

  ModelPoint scale(double factor) => ModelPoint(xMm * factor, yMm * factor);

  @override
  bool operator ==(Object other) =>
      other is ModelPoint && other.xMm == xMm && other.yMm == yMm;

  @override
  int get hashCode => Object.hash(xMm, yMm);

  @override
  String toString() => 'ModelPoint(x=${xMm}mm, y=${yMm}mm)';
}
