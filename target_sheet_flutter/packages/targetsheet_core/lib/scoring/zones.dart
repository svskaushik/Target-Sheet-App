import '../faces/target_face.dart';
import '../geometry/coordinate_system.dart';

double defaultGaugeMm(RuleBody body, TargetSystem system, {double? bulletMm}) =>
    throw UnimplementedError();

/// One of 'V', '5', '4', '3', '2', '1', 'M'.
String computeZone(ModelPoint p, TargetFace face, double gaugeMm) =>
    throw UnimplementedError();

({int points, bool isV}) zoneValue(String zoneKey) =>
    throw UnimplementedError();
