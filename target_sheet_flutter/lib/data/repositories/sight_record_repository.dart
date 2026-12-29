import 'package:drift/drift.dart';
import 'package:targetsheet_core/core.dart';

import '../db/database.dart';

abstract interface class SightRecordRepository {
  /// Newest recordedAt first, then newest createdAt.
  Stream<List<SightRecord>> watchForRifle(String rifleId);

  /// 02 section 9: the newest exact match, else the newest for the same rifle
  /// and distance with any ammunition.
  Future<({SightRecord record, bool otherAmmunition})?> current({
    required String rifleId,
    String? ammunitionId,
    required Distance distance,
  });
  Future<void> add(SightRecord r);
  Future<void> delete(String id);
  Future<void> restore(String id);
}

/// [newestFirst] holds the live records of one rifle and distance.
({SightRecord record, bool otherAmmunition})? currentSightRecord(
  Iterable<SightRecord> newestFirst,
  String? ammunitionId,
) {
  for (final r in newestFirst) {
    if (r.ammunitionId == ammunitionId) {
      return (record: r, otherAmmunition: false);
    }
  }
  final other = newestFirst.firstOrNull;
  return other == null ? null : (record: other, otherAmmunition: true);
}

class DriftSightRecordRepository implements SightRecordRepository {
  DriftSightRecordRepository(this._db, {DateTime Function()? now})
    : _now = now ?? utcNow;

  final TargetSheetDatabase _db;
  final DateTime Function() _now;

  SimpleSelectStatement<$SightRecordsTable, SightRecordRow> _live(
    String rifleId,
  ) => _db.select(_db.sightRecords)
    ..where((t) => t.rifleId.equals(rifleId) & t.deletedAt.isNull())
    ..orderBy([
      (t) => OrderingTerm.desc(t.recordedAt),
      (t) => OrderingTerm.desc(t.createdAt),
    ]);

  @override
  Stream<List<SightRecord>> watchForRifle(String rifleId) =>
      _live(rifleId).map(_model).watch();

  @override
  Future<({SightRecord record, bool otherAmmunition})?> current({
    required String rifleId,
    String? ammunitionId,
    required Distance distance,
  }) async {
    final query = _live(rifleId)
      ..where(
        (t) =>
            t.distanceValue.equals(distance.value) &
            t.distanceUnit.equalsValue(distance.unit),
      );
    return currentSightRecord(await query.map(_model).get(), ammunitionId);
  }

  @override
  Future<void> add(SightRecord r) => _db
      .into(_db.sightRecords)
      .insert(
        SightRecordRow(
          id: r.id,
          createdAt: toMillis(r.createdAt),
          updatedAt: toMillis(r.updatedAt),
          deletedAt: r.deletedAt == null ? null : toMillis(r.deletedAt!),
          rifleId: r.rifleId,
          ammunitionId: r.ammunitionId,
          distanceValue: r.distanceValue,
          distanceUnit: r.distanceUnit,
          elevationMoa: r.elevationMoa,
          windZeroMoa: r.windZeroMoa,
          aperture: r.aperture,
          note: r.note,
          sourceSeriesId: r.sourceSeriesId,
          recordedAt: toMillis(r.recordedAt),
        ).toCompanion(false),
      );

  @override
  Future<void> delete(String id) async {
    final now = toMillis(_now());
    await (_db.update(
      _db.sightRecords,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      SightRecordsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(
      _db.sightRecords,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).write(
      SightRecordsCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(toMillis(_now())),
      ),
    );
  }

  static SightRecord _model(SightRecordRow r) => SightRecord(
    id: r.id,
    createdAt: fromMillis(r.createdAt),
    updatedAt: fromMillis(r.updatedAt),
    deletedAt: r.deletedAt == null ? null : fromMillis(r.deletedAt!),
    rifleId: r.rifleId,
    ammunitionId: r.ammunitionId,
    distanceValue: r.distanceValue,
    distanceUnit: r.distanceUnit,
    elevationMoa: r.elevationMoa,
    windZeroMoa: r.windZeroMoa,
    aperture: r.aperture,
    note: r.note,
    sourceSeriesId: r.sourceSeriesId,
    recordedAt: fromMillis(r.recordedAt),
  );
}
