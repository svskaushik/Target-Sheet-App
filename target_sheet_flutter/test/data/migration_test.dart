// Schema snapshots (03 section 1, rule 7). When schemaVersion goes up, dump a
// new snapshot, regenerate, and add a test that carries real rows across:
//   dart run drift_dev schema dump lib/data/db/database.dart drift_schemas/
//   dart run drift_dev schema generate drift_schemas/ test/data/generated/
// then add `// ignore_for_file: strict_raw_type` to the generated schema files.
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/db/database.dart';

import 'generated/schema.dart';
import 'support.dart';

void main() {
  test('a new database matches the newest snapshot', () async {
    final db = memoryDatabase();
    addTearDown(db.close);
    final version = db.schemaVersion;
    expect(GeneratedHelper.versions.last, version);
    await db.customSelect('SELECT 1').get();
    await db.validateDatabaseSchema();
  });

  test('the version 1 snapshot opens as the current database', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final connection = await verifier.startAt(1);
    final db = TargetSheetDatabase(connection);
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);
  });
}
