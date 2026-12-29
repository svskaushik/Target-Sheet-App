import 'dart:math' as math;

enum DistanceUnit { yd, m }

/// A range distance as published: a whole number of yards or metres.
final class Distance {
  const Distance(this.value, this.unit);

  final int value;
  final DistanceUnit unit;

  double get metres => unit == DistanceUnit.yd ? value * 0.9144 : value * 1.0;

  /// Size of one minute of angle at this distance.
  double get mmPerMoa => metres * 1000 * math.tan(math.pi / (180 * 60));

  @override
  bool operator ==(Object other) =>
      other is Distance && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => '$value ${unit.name}';
}
