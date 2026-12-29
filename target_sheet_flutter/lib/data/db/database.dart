import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:targetsheet_core/core.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Rifles,
    AmmunitionTable,
    SightRecords,
    SeriesTable,
    Shots,
    AppSettingsTable,
  ],
)
class TargetSheetDatabase extends _$TargetSheetDatabase {
  TargetSheetDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// `targetsheet_v2.sqlite` in the support folder (03 section 1). The old
/// `targetsheet.db` is never touched.
QueryExecutor _open() => driftDatabase(
  name: 'targetsheet_v2',
  native: const DriftNativeOptions(
    databaseDirectory: getApplicationSupportDirectory,
  ),
);

/// Stored form of a time: UTC milliseconds.
int toMillis(DateTime time) => time.millisecondsSinceEpoch;

DateTime fromMillis(int millis) =>
    DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);

/// The current time at the precision that is stored.
DateTime utcNow() => fromMillis(toMillis(DateTime.now()));
