import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/database.dart';
import 'snapshot_store.dart';

/// Removes rows deleted more than 30 days ago (03 section 1, rule 4). Call at
/// app start. A snapshot is taken first; if it fails nothing is removed. No
/// snapshot is taken when there is nothing to remove, so that idle starts do
/// not push older snapshots out.
Future<void> purgeDeleted(
  TargetSheetDatabase db,
  SnapshotStore snapshots, {
  DateTime Function() now = utcNow,
}) async {
  final cutoff = toMillis(now().subtract(const Duration(days: 30)));

  Expression<bool> old(GeneratedColumn<int> deletedAt) =>
      deletedAt.isSmallerThanValue(cutoff);
  Expression<bool> none(
    ResultSetImplementation<HasResultSet, Object?> table,
    Expression<bool> where,
  ) => notExistsQuery(
    db.selectOnly(table)
      ..addColumns([const Constant(1)])
      ..where(where),
  );

  // The default rifle setting is a row that points at a rifle too.
  final setting = await (db.select(
    db.appSettingsTable,
  )..where((t) => t.key.equals('defaultRifleId'))).getSingleOrNull();
  final defaultRifle = setting == null
      ? null
      : jsonDecode(setting.valueJson) as String?;

  Expression<bool> unusedRifle($RiflesTable t) {
    var unused =
        old(t.deletedAt) &
        none(db.seriesTable, db.seriesTable.rifleId.equalsExp(t.id)) &
        none(db.sightRecords, db.sightRecords.rifleId.equalsExp(t.id));
    if (defaultRifle != null) unused &= t.id.equals(defaultRifle).not();
    return unused;
  }

  Expression<bool> unusedAmmunition($AmmunitionTableTable t) =>
      old(t.deletedAt) &
      none(db.seriesTable, db.seriesTable.ammunitionId.equalsExp(t.id)) &
      none(db.sightRecords, db.sightRecords.ammunitionId.equalsExp(t.id));

  final candidates = [
    db.select(db.shots)..where((t) => old(t.deletedAt)),
    db.select(db.sightRecords)..where((t) => old(t.deletedAt)),
    // A series goes if every shot it still has is going too.
    db.select(db.seriesTable)..where(
      (t) =>
          old(t.deletedAt) &
          none(
            db.shots,
            db.shots.seriesId.equalsExp(t.id) &
                (db.shots.deletedAt.isNull() |
                    db.shots.deletedAt.isBiggerOrEqualValue(cutoff)),
          ),
    ),
    db.select(db.rifles)..where(unusedRifle),
    db.select(db.ammunitionTable)..where(unusedAmmunition),
  ];
  var anything = false;
  for (final query in candidates) {
    if ((await query.get()).isNotEmpty) anything = true;
  }
  if (!anything) return;

  await snapshots.take();

  await db.transaction(() async {
    await (db.delete(db.shots)..where((t) => old(t.deletedAt))).go();
    await (db.delete(db.sightRecords)..where((t) => old(t.deletedAt))).go();

    final series =
        await (db.select(db.seriesTable)..where(
              (t) =>
                  old(t.deletedAt) &
                  none(db.shots, db.shots.seriesId.equalsExp(t.id)),
            ))
            .map((r) => r.id)
            .get();
    // updatedAt is left alone: housekeeping must not beat a user's edit when
    // backups are merged.
    await (db.update(db.sightRecords)
          ..where((t) => t.sourceSeriesId.isIn(series)))
        .write(const SightRecordsCompanion(sourceSeriesId: Value(null)));
    await (db.delete(db.seriesTable)..where((t) => t.id.isIn(series))).go();

    await (db.delete(db.rifles)..where(unusedRifle)).go();
    await (db.delete(db.ammunitionTable)..where(unusedAmmunition)).go();
  });
}
