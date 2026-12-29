import '../faces/target_face.dart';
import '../geometry/coordinate_system.dart';

double defaultGaugeMm(RuleBody body, TargetSystem system, {double? bulletMm}) {
  const standard = 7.82;
  if (body == RuleBody.dcra && system == TargetSystem.electronic) {
    return bulletMm ?? standard;
  }
  return standard;
}

/// One of 'V', '5', '4', '3', '2', '1', 'M'.
String computeZone(ModelPoint p, TargetFace face, double gaugeMm) {
  // The frame is tested first: outside it, a ring's circle hits nothing.
  if (p.xMm.abs() > face.frameWidthMm / 2 ||
      p.yMm.abs() > face.frameHeightMm / 2) {
    return 'M';
  }
  for (final zone in face.zones) {
    if (p.magnitude <= zone.diameterMm / 2 + gaugeMm / 2 + 1e-6) {
      return zone.key;
    }
  }
  return '1';
}

({int points, bool isV}) zoneValue(String zoneKey) => switch (zoneKey) {
  'V' => (points: 5, isV: true),
  'M' => (points: 0, isV: false),
  _ => (points: int.parse(zoneKey), isV: false),
};
