import '../model/enums.dart';
import '../model/series.dart';
import '../model/shot.dart';

List<Shot> countingShots(Series s) => throw UnimplementedError();

/// Same order as `s.shots`; '–' when over the limit.
List<String> shotLabels(Series s) => throw UnimplementedError();

/// Null when the series is complete.
ShotKind? nextShotKind(Series s) => throw UnimplementedError();

List<Conversion> conversionOptions(Series s) => throw UnimplementedError();

({int points, int v, int fired}) totalOf(Series s) =>
    throw UnimplementedError();
