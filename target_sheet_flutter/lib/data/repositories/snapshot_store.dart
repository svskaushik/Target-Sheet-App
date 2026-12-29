import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/database.dart';

abstract interface class SnapshotStore {
  /// Copies the database, keeping the last three copies.
  Future<void> take();
}

/// Numbered copies in `snapshots/` beside the database.
class DriftSnapshotStore implements SnapshotStore {
  DriftSnapshotStore(
    this._db, {
    this._supportDirectory = getApplicationSupportDirectory,
  });

  final TargetSheetDatabase _db;
  final Future<Directory> Function() _supportDirectory;

  static final _name = RegExp(r'^snapshot-(\d+)\.sqlite$');

  @override
  Future<void> take() async {
    final folder = Directory(
      p.join((await _supportDirectory()).path, 'snapshots'),
    );
    await folder.create(recursive: true);
    final old = <int, File>{};
    await for (final entry in folder.list()) {
      final match = _name.firstMatch(p.basename(entry.path));
      if (entry is File && match != null) {
        old[int.parse(match.group(1)!)] = entry;
      }
    }
    final numbers = old.keys.toList()..sort();
    final next = numbers.isEmpty ? 1 : numbers.last + 1;

    // Written under another name first, so a half copy never counts.
    final part = File(p.join(folder.path, 'snapshot.part'));
    if (await part.exists()) await part.delete();
    await _db.customStatement('VACUUM INTO ?', [part.path]);
    await part.rename(p.join(folder.path, 'snapshot-$next.sqlite'));

    for (var i = 0; i < numbers.length - 2; i++) {
      await old[numbers[i]]!.delete();
    }
  }
}
