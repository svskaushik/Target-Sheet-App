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
GroupStats? groupStats(Series s, GroupView view) => throw UnimplementedError();
