import 'package:drift/drift.dart';
import 'package:targetsheet_core/core.dart';

import '../db/database.dart';

abstract interface class RifleRepository {
  Stream<List<Rifle>> watchAll();

  /// Also finds deleted rows.
  Future<Rifle?> byId(String id);
  Future<void> save(Rifle r);
  Future<void> delete(String id);
  Future<void> restore(String id);
}

class DriftRifleRepository implements RifleRepository {
  DriftRifleRepository(this._db, {DateTime Function()? now})
    : _now = now ?? utcNow;

  final TargetSheetDatabase _db;
  final DateTime Function() _now;

  @override
  Stream<List<Rifle>> watchAll() =>
      (_db.select(_db.rifles)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.sortOrder),
              (t) => OrderingTerm(expression: t.name),
            ]))
          .map(_model)
          .watch();

  @override
  Future<Rifle?> byId(String id) => (_db.select(
    _db.rifles,
  )..where((t) => t.id.equals(id))).map(_model).getSingleOrNull();

  @override
  Future<void> save(Rifle r) => _db
      .into(_db.rifles)
      .insertOnConflictUpdate(
        RifleRow(
          id: r.id,
          createdAt: toMillis(r.createdAt),
          updatedAt: toMillis(_now()),
          deletedAt: r.deletedAt == null ? null : toMillis(r.deletedAt!),
          name: r.name,
          clicksPerMoa: r.clicksPerMoa,
          bulletDiameterMm: r.bulletDiameterMm,
          notes: r.notes,
          sortOrder: r.sortOrder,
        ).toCompanion(false),
      );

  @override
  Future<void> delete(String id) async {
    final now = toMillis(_now());
    await (_db.update(_db.rifles)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .write(RiflesCompanion(deletedAt: Value(now), updatedAt: Value(now)));
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(
      _db.rifles,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).write(
      RiflesCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(toMillis(_now())),
      ),
    );
  }

  static Rifle _model(RifleRow r) => Rifle(
    id: r.id,
    createdAt: fromMillis(r.createdAt),
    updatedAt: fromMillis(r.updatedAt),
    deletedAt: r.deletedAt == null ? null : fromMillis(r.deletedAt!),
    name: r.name,
    clicksPerMoa: r.clicksPerMoa,
    bulletDiameterMm: r.bulletDiameterMm,
    notes: r.notes,
    sortOrder: r.sortOrder,
  );
}
