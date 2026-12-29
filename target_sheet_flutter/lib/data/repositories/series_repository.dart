import 'package:drift/drift.dart';
import 'package:targetsheet_core/core.dart';

import '../db/database.dart';

abstract interface class SeriesRepository {
  /// Newest shotAt first.
  Stream<List<Series>> watchFinished();

  /// Latest deleted first, each with the shots that restoring would bring back.
  Stream<List<Series>> watchDeleted();
  Stream<Series?> watchInProgress();

  /// Also finds deleted rows.
  Future<Series?> byId(String id);

  /// Writes the series and all its shots. Shots no longer listed are
  /// soft-deleted; listed ones have deletedAt cleared.
  Future<void> saveSeries(Series s);
  Future<void> deleteSeries(String id);

  /// A series in progress comes back finished if another is already open.
  Future<void> restoreSeries(String id);
}

/// Refuses a series that `saveSeries` must not write.
void checkSeries(Series s) {
  final ids = <String>{};
  final seqs = <int>{};
  for (final shot in s.shots) {
    if (shot.seriesId != s.id) {
      throw ArgumentError('Shot ${shot.id} belongs to ${shot.seriesId}');
    }
    if (!ids.add(shot.id)) throw ArgumentError('Shot ${shot.id} listed twice');
    if (!seqs.add(shot.seq)) throw ArgumentError('Two shots at ${shot.seq}');
  }
}

class DriftSeriesRepository implements SeriesRepository {
  DriftSeriesRepository(this._db, {DateTime Function()? now})
    : _now = now ?? utcNow;

  final TargetSheetDatabase _db;
  final DateTime Function() _now;

  $$SeriesTableTableTableManager get _series => _db.managers.seriesTable;

  /// Series joined to their live shots; a deleted series also gets the shots
  /// deleted with it.
  JoinedSelectStatement<HasResultSet, dynamic> _query(
    Expression<bool> where,
    List<OrderingTerm> order,
  ) {
    final series = _db.seriesTable;
    final shots = _db.shots;
    return _db.select(series).join([
        leftOuterJoin(
          shots,
          shots.seriesId.equalsExp(series.id) &
              (shots.deletedAt.isNull() |
                  shots.deletedAt.equalsExp(series.deletedAt)),
        ),
      ])
      ..where(where)
      ..orderBy([
        ...order,
        OrderingTerm(expression: series.id),
        OrderingTerm(expression: shots.seq),
      ]);
  }

  List<Series> _read(List<TypedResult> rows) {
    final series = <String, SeriesRow>{};
    final shots = <String, List<Shot>>{};
    for (final row in rows) {
      final s = row.readTable(_db.seriesTable);
      series[s.id] = s;
      final list = shots.putIfAbsent(s.id, () => []);
      final shot = row.readTableOrNull(_db.shots);
      if (shot != null) list.add(_shot(shot));
    }
    return [for (final s in series.values) _model(s, shots[s.id]!)];
  }

  @override
  Stream<List<Series>> watchFinished() => _query(
    _db.seriesTable.deletedAt.isNull() &
        _db.seriesTable.status.equalsValue(SeriesStatus.finished),
    [OrderingTerm.desc(_db.seriesTable.shotAt)],
  ).watch().map(_read);

  @override
  Stream<List<Series>> watchDeleted() => _query(
    _db.seriesTable.deletedAt.isNotNull(),
    [OrderingTerm.desc(_db.seriesTable.deletedAt)],
  ).watch().map(_read);

  @override
  Stream<Series?> watchInProgress() => _query(
    _db.seriesTable.deletedAt.isNull() &
        _db.seriesTable.status.equalsValue(SeriesStatus.inProgress),
    [OrderingTerm.desc(_db.seriesTable.updatedAt)],
  ).watch().map((rows) => _read(rows).firstOrNull);

  @override
  Future<Series?> byId(String id) async => _read(
    await _query(_db.seriesTable.id.equals(id), const []).get(),
  ).firstOrNull;

  @override
  Future<void> saveSeries(Series s) async {
    checkSeries(s);
    final now = _now();
    await _db.transaction(() async {
      await _db
          .into(_db.seriesTable)
          .insertOnConflictUpdate(
            _seriesRow(s.copyWith(updatedAt: now)).toCompanion(false),
          );
      await (_db.update(_db.shots)..where(
            (t) =>
                t.seriesId.equals(s.id) &
                t.deletedAt.isNull() &
                t.id.isNotIn([for (final shot in s.shots) shot.id]),
          ))
          .write(
            ShotsCompanion(
              deletedAt: Value(toMillis(now)),
              updatedAt: Value(toMillis(now)),
            ),
          );
      for (final shot in s.shots) {
        await _db
            .into(_db.shots)
            .insertOnConflictUpdate(
              _shotRow(shot.copyWith(deletedAt: () => null)).toCompanion(false),
            );
      }
    });
  }

  @override
  Future<void> deleteSeries(String id) => _db.transaction(() async {
    final row = await _series.filter((f) => f.id(id)).getSingleOrNull();
    if (row == null || row.deletedAt != null) return;
    final now = toMillis(_now());
    await (_db.update(_db.shots)
          ..where((t) => t.seriesId.equals(id) & t.deletedAt.isNull()))
        .write(ShotsCompanion(deletedAt: Value(now), updatedAt: Value(now)));
    await (_db.update(_db.seriesTable)..where((t) => t.id.equals(id))).write(
      SeriesTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  @override
  Future<void> restoreSeries(String id) => _db.transaction(() async {
    final row = await _series.filter((f) => f.id(id)).getSingleOrNull();
    final stamp = row?.deletedAt;
    if (stamp == null) return;
    // Only one series may be in progress (03 section 4).
    final finish =
        row!.status == SeriesStatus.inProgress &&
        (await (_db.select(_db.seriesTable)..where(
                  (t) =>
                      t.deletedAt.isNull() &
                      t.status.equalsValue(SeriesStatus.inProgress),
                ))
                .get())
            .isNotEmpty;
    final now = toMillis(_now());
    await (_db.update(
      _db.shots,
    )..where((t) => t.seriesId.equals(id) & t.deletedAt.equals(stamp))).write(
      ShotsCompanion(deletedAt: const Value(null), updatedAt: Value(now)),
    );
    await (_db.update(_db.seriesTable)..where((t) => t.id.equals(id))).write(
      SeriesTableCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(now),
        status: finish
            ? const Value(SeriesStatus.finished)
            : const Value.absent(),
      ),
    );
  });
}

DateTime? _time(int? millis) => millis == null ? null : fromMillis(millis);
int? _millis(DateTime? time) => time == null ? null : toMillis(time);

Series _model(SeriesRow r, List<Shot> shots) => Series(
  id: r.id,
  createdAt: fromMillis(r.createdAt),
  updatedAt: fromMillis(r.updatedAt),
  deletedAt: _time(r.deletedAt),
  status: r.status,
  entryMode: r.entryMode,
  shotAt: fromMillis(r.shotAt),
  faceId: r.faceId,
  faceLabel: r.faceLabel,
  distanceValue: r.distanceValue,
  distanceUnit: r.distanceUnit,
  targetSystem: r.targetSystem,
  gaugeMm: r.gaugeMm,
  clicksPerMoa: r.clicksPerMoa,
  convertibleSighters: r.convertibleSighters,
  countingShots: r.countingShots,
  conversion: r.conversion,
  sightersDone: r.sightersDone,
  rifleId: r.rifleId,
  ammunitionId: r.ammunitionId,
  currentWindMoa: r.currentWindMoa,
  currentElevMoa: r.currentElevMoa,
  aperture: r.aperture,
  location: r.location,
  targetNumber: r.targetNumber,
  title: r.title,
  notes: r.notes,
  conditionsJson: r.conditionsJson,
  eventId: r.eventId,
  eventStageId: r.eventStageId,
  shots: shots,
);

SeriesRow _seriesRow(Series s) => SeriesRow(
  id: s.id,
  createdAt: toMillis(s.createdAt),
  updatedAt: toMillis(s.updatedAt),
  deletedAt: _millis(s.deletedAt),
  status: s.status,
  entryMode: s.entryMode,
  shotAt: toMillis(s.shotAt),
  faceId: s.faceId,
  faceLabel: s.faceLabel,
  distanceValue: s.distanceValue,
  distanceUnit: s.distanceUnit,
  targetSystem: s.targetSystem,
  gaugeMm: s.gaugeMm,
  clicksPerMoa: s.clicksPerMoa,
  convertibleSighters: s.convertibleSighters,
  countingShots: s.countingShots,
  conversion: s.conversion,
  sightersDone: s.sightersDone,
  rifleId: s.rifleId,
  ammunitionId: s.ammunitionId,
  currentWindMoa: s.currentWindMoa,
  currentElevMoa: s.currentElevMoa,
  aperture: s.aperture,
  location: s.location,
  targetNumber: s.targetNumber,
  title: s.title,
  notes: s.notes,
  conditionsJson: s.conditionsJson,
  eventId: s.eventId,
  eventStageId: s.eventStageId,
);

Shot _shot(ShotRow r) => Shot(
  id: r.id,
  createdAt: fromMillis(r.createdAt),
  updatedAt: fromMillis(r.updatedAt),
  deletedAt: _time(r.deletedAt),
  seriesId: r.seriesId,
  seq: r.seq,
  kind: r.kind,
  xMm: r.xMm,
  yMm: r.yMm,
  computedZone: r.computedZone,
  signalledZone: r.signalledZone,
  windMoa: r.windMoa,
  elevMoa: r.elevMoa,
  call: r.call,
  excludedFromGroup: r.excludedFromGroup,
  note: r.note,
  importedJson: r.importedJson,
);

ShotRow _shotRow(Shot s) => ShotRow(
  id: s.id,
  createdAt: toMillis(s.createdAt),
  updatedAt: toMillis(s.updatedAt),
  deletedAt: _millis(s.deletedAt),
  seriesId: s.seriesId,
  seq: s.seq,
  kind: s.kind,
  xMm: s.xMm,
  yMm: s.yMm,
  computedZone: s.computedZone,
  signalledZone: s.signalledZone,
  windMoa: s.windMoa,
  elevMoa: s.elevMoa,
  call: s.call,
  excludedFromGroup: s.excludedFromGroup,
  note: s.note,
  importedJson: s.importedJson,
);
