/// What the Shoot tab and the new series sheet show (04 §4).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/sight_record_repository.dart';
import '../../state/providers.dart';

final shootSettingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);
final finishedSeriesProvider = StreamProvider<List<Series>>(
  (ref) => ref.watch(seriesRepositoryProvider).watchFinished(),
);
final riflesProvider = StreamProvider<List<Rifle>>(
  (ref) => ref.watch(rifleRepositoryProvider).watchAll(),
);
final ammunitionProvider = StreamProvider<List<Ammunition>>(
  (ref) => ref.watch(ammunitionRepositoryProvider).watchAll(),
);
final sightRecordsProvider = StreamProvider.family<List<SightRecord>, String>(
  (ref, rifleId) =>
      ref.watch(sightRecordRepositoryProvider).watchForRifle(rifleId),
);

/// What the new series sheet collects.
typedef SeriesSetup = ({
  RuleBody body,
  DistanceUnit unit,
  int? distance,
  int countingShots,
  int sighters,
  String? rifleId,
  String? ammunitionId,
  TargetSystem system,
  DateTime? shotAt,
});

/// As [last] was shot, or from the settings before there is one. A rifle or
/// ammunition that has gone is not carried over.
SeriesSetup setupFrom(
  Series? last, {
  required AppSettings settings,
  required List<Rifle> rifles,
  required List<Ammunition> ammunition,
}) {
  final face = last == null ? null : faceById(last.faceId);
  String? rifle(String? id) => rifles.any((r) => r.id == id) ? id : null;
  return (
    body: face?.body ?? settings.defaultBody ?? RuleBody.icfra,
    unit: face?.distance.unit ?? settings.defaultUnit ?? DistanceUnit.yd,
    distance: face?.distance.value,
    countingShots: last?.countingShots ?? settings.defaultCountingShots,
    sighters: last?.convertibleSighters ?? 2,
    rifleId: last != null && last.rifleId == null
        ? null
        : rifle(last?.rifleId) ?? rifle(settings.defaultRifleId),
    ammunitionId: ammunition.any((a) => a.id == last?.ammunitionId)
        ? last?.ammunitionId
        : null,
    system: last?.targetSystem ?? TargetSystem.handMarked,
    shotAt: null,
  );
}

/// Finishing now would count the sighters as not converted, unasked.
bool conversionUnanswered(Series s) =>
    s.conversion == null && conversionOptions(s).length > 1;

/// The newest series at each of the last three distances. [newestFirst] may
/// hold targets this version does not know; they are left out.
List<Series> lastThreeDistances(List<Series> newestFirst) {
  final seen = <(RuleBody, Distance)>{};
  return [
    for (final s in newestFirst)
      if (faceById(s.faceId) case final face?)
        if (seen.add((face.body, face.distance))) s,
  ].take(3).toList();
}

/// The saved setting a series at [distance] would start from (02 section 9).
({SightRecord record, bool otherAmmunition})? savedSetting(
  List<SightRecord> newestFirst,
  String? ammunitionId,
  Distance distance,
) => currentSightRecord(
  newestFirst.where(
    (r) => Distance(r.distanceValue, r.distanceUnit) == distance,
  ),
  ammunitionId,
);

/// The finished series fired on the day of [now], and their total.
({int series, int points, int v}) totalForDay(List<Series> all, DateTime now) {
  var series = 0, points = 0, v = 0;
  final day = now.toLocal();
  for (final s in all) {
    final at = s.shotAt.toLocal();
    if (at.year != day.year || at.month != day.month || at.day != day.day) {
      continue;
    }
    final total = totalOf(s);
    series++;
    points += total.points;
    v += total.v;
  }
  return (series: series, points: points, v: v);
}

/// An elevation as the number on the shooter's sight.
String elevationText(double moa) =>
    moa.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
