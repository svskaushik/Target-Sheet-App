import '../geometry/distance.dart';

/// 'x' joins with F-Class in v1.1.
enum Tally { none, v }

enum RuleBody { nraUk, icfra, dcra }

enum TargetSystem { handMarked, electronic }

final class Zone {
  const Zone({
    required this.key,
    required this.points,
    required this.tally,
    required this.diameterMm,
  });

  final String key;
  final int points;
  final Tally tally;
  final double diameterMm;
}

final class TargetFace {
  const TargetFace({
    required this.id,
    required this.body,
    required this.distance,
    required this.edition,
    required this.label,
    required this.ruleSource,
    required this.validFrom,
    required this.aimMm,
    required this.frameWidthMm,
    required this.frameHeightMm,
    required this.zones,
  });

  /// For example 'icfra-tr-600y@2024'.
  final String id;
  final RuleBody body;
  final Distance distance;
  final String edition, label, ruleSource;
  final DateTime validFrom;
  final double aimMm, frameWidthMm, frameHeightMm;

  /// Inner to outer: V, 5, 4, 3, 2.
  final List<Zone> zones;
}
