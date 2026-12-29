import 'package:drift/drift.dart';
import 'package:targetsheet_core/core.dart';

import '../db/database.dart';

abstract interface class AmmunitionRepository {
  Stream<List<Ammunition>> watchAll();

  /// Also finds deleted rows.
  Future<Ammunition?> byId(String id);
  Future<void> save(Ammunition a);
  Future<void> delete(String id);
  Future<void> restore(String id);
}

class DriftAmmunitionRepository implements AmmunitionRepository {
  DriftAmmunitionRepository(this._db, {DateTime Function()? now})
    : _now = now ?? utcNow;

  final TargetSheetDatabase _db;
  final DateTime Function() _now;

  @override
  Stream<List<Ammunition>> watchAll() =>
      (_db.select(_db.ammunitionTable)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm(expression: t.name)]))
          .map(_model)
          .watch();

  @override
  Future<Ammunition?> byId(String id) => (_db.select(
    _db.ammunitionTable,
  )..where((t) => t.id.equals(id))).map(_model).getSingleOrNull();

  @override
  Future<void> save(Ammunition a) => _db
      .into(_db.ammunitionTable)
      .insertOnConflictUpdate(
        AmmunitionRow(
          id: a.id,
          createdAt: toMillis(a.createdAt),
          updatedAt: toMillis(_now()),
          deletedAt: a.deletedAt == null ? null : toMillis(a.deletedAt!),
          name: a.name,
          notes: a.notes,
        ).toCompanion(false),
      );

  @override
  Future<void> delete(String id) async {
    final now = toMillis(_now());
    await (_db.update(
      _db.ammunitionTable,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).write(
      AmmunitionTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  @override
  Future<void> restore(String id) async {
    await (_db.update(
      _db.ammunitionTable,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNotNull())).write(
      AmmunitionTableCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(toMillis(_now())),
      ),
    );
  }

  static Ammunition _model(AmmunitionRow r) => Ammunition(
    id: r.id,
    createdAt: fromMillis(r.createdAt),
    updatedAt: fromMillis(r.updatedAt),
    deletedAt: r.deletedAt == null ? null : fromMillis(r.deletedAt!),
    name: r.name,
    notes: r.notes,
  );
}
