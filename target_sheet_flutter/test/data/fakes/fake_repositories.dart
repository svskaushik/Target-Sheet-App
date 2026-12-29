// In-memory repositories for state and widget tests. They follow the same
// tests as the drift ones, but have no foreign keys or column checks.
import 'dart:async';

import 'package:target_sheet/data/repositories/ammunition_repository.dart';
import 'package:target_sheet/data/repositories/rifle_repository.dart';
import 'package:target_sheet/data/repositories/series_repository.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/data/repositories/sight_record_repository.dart';
import 'package:target_sheet/data/repositories/snapshot_store.dart';
import 'package:targetsheet_core/core.dart';

/// Emits the current value on listen and again after every change.
class _Changes {
  final _controller = StreamController<void>.broadcast(sync: true);

  void notify() => _controller.add(null);

  Stream<T> watch<T>(T Function() read) => Stream.multi((out) {
    out.add(read());
    final sub = _controller.stream.listen((_) => out.add(read()));
    out.onCancel = sub.cancel;
  });
}

DateTime _realNow() => DateTime.now().toUtc();

class FakeSeriesRepository implements SeriesRepository {
  FakeSeriesRepository({DateTime Function()? now}) : _now = now ?? _realNow;

  final DateTime Function() _now;
  final _changes = _Changes();

  /// Every row, including deleted series and shots.
  final _rows = <String, Series>{};

  /// While set, every write throws it and changes nothing.
  Object? failWith;

  Series _view(Series s) => s.copyWith(
    shots: [
      for (final x in s.shots)
        if (x.deletedAt == null || x.deletedAt == s.deletedAt) x,
    ]..sort((a, b) => a.seq.compareTo(b.seq)),
  );

  List<Series> _where(bool Function(Series) test) => [
    for (final s in _rows.values)
      if (test(s)) _view(s),
  ];

  @override
  Stream<List<Series>> watchFinished() => _changes.watch(
    () =>
        _where((s) => s.deletedAt == null && s.status == SeriesStatus.finished)
          ..sort((a, b) => b.shotAt.compareTo(a.shotAt)),
  );

  @override
  Stream<List<Series>> watchDeleted() => _changes.watch(
    () =>
        _where((s) => s.deletedAt != null)
          ..sort((a, b) => b.deletedAt!.compareTo(a.deletedAt!)),
  );

  @override
  Stream<Series?> watchInProgress() => _changes.watch(() {
    final open = _where(
      (s) => s.deletedAt == null && s.status == SeriesStatus.inProgress,
    )..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return open.firstOrNull;
  });

  @override
  Future<Series?> byId(String id) async {
    final s = _rows[id];
    return s == null ? null : _view(s);
  }

  void _put(Series s) {
    if (failWith case final error?) throw error;
    _rows[s.id] = s;
    _changes.notify();
  }

  @override
  Future<void> saveSeries(Series s) async {
    checkSeries(s);
    final now = _now();
    final kept = {for (final x in s.shots) x.id};
    _put(
      s.copyWith(
        updatedAt: now,
        shots: [
          for (final x in s.shots) x.copyWith(deletedAt: () => null),
          for (final x in _rows[s.id]?.shots ?? const <Shot>[])
            if (!kept.contains(x.id))
              x.deletedAt == null
                  ? x.copyWith(deletedAt: () => now, updatedAt: now)
                  : x,
        ],
      ),
    );
  }

  @override
  Future<void> deleteSeries(String id) async {
    final s = _rows[id];
    if (s == null || s.deletedAt != null) return;
    final now = _now();
    _put(
      s.copyWith(
        deletedAt: () => now,
        updatedAt: now,
        shots: [
          for (final x in s.shots)
            x.deletedAt == null
                ? x.copyWith(deletedAt: () => now, updatedAt: now)
                : x,
        ],
      ),
    );
  }

  @override
  Future<void> restoreSeries(String id) async {
    final s = _rows[id];
    if (s == null || s.deletedAt == null) return;
    final finish =
        s.status == SeriesStatus.inProgress &&
        _rows.values.any(
          (x) => x.deletedAt == null && x.status == SeriesStatus.inProgress,
        );
    final now = _now();
    _put(
      s.copyWith(
        status: finish ? SeriesStatus.finished : null,
        deletedAt: () => null,
        updatedAt: now,
        shots: [
          for (final x in s.shots)
            x.deletedAt == s.deletedAt
                ? x.copyWith(deletedAt: () => null, updatedAt: now)
                : x,
        ],
      ),
    );
  }
}

class FakeRifleRepository implements RifleRepository {
  FakeRifleRepository({DateTime Function()? now}) : _now = now ?? _realNow;

  final DateTime Function() _now;
  final _changes = _Changes();
  final _rows = <String, Rifle>{};

  @override
  Stream<List<Rifle>> watchAll() => _changes.watch(
    () => _rows.values.where((r) => r.deletedAt == null).toList()
      ..sort((a, b) {
        final order = a.sortOrder.compareTo(b.sortOrder);
        return order != 0 ? order : a.name.compareTo(b.name);
      }),
  );

  @override
  Future<Rifle?> byId(String id) async => _rows[id];

  void _put(Rifle r) {
    _rows[r.id] = r;
    _changes.notify();
  }

  @override
  Future<void> save(Rifle r) async => _put(r.copyWith(updatedAt: _now()));

  @override
  Future<void> delete(String id) async {
    final r = _rows[id];
    if (r == null || r.deletedAt != null) return;
    final now = _now();
    _put(r.copyWith(deletedAt: () => now, updatedAt: now));
  }

  @override
  Future<void> restore(String id) async {
    final r = _rows[id];
    if (r == null || r.deletedAt == null) return;
    _put(r.copyWith(deletedAt: () => null, updatedAt: _now()));
  }
}

class FakeAmmunitionRepository implements AmmunitionRepository {
  FakeAmmunitionRepository({DateTime Function()? now}) : _now = now ?? _realNow;

  final DateTime Function() _now;
  final _changes = _Changes();
  final _rows = <String, Ammunition>{};

  @override
  Stream<List<Ammunition>> watchAll() => _changes.watch(
    () =>
        _rows.values.where((a) => a.deletedAt == null).toList()
          ..sort((a, b) => a.name.compareTo(b.name)),
  );

  @override
  Future<Ammunition?> byId(String id) async => _rows[id];

  void _put(Ammunition a) {
    _rows[a.id] = a;
    _changes.notify();
  }

  @override
  Future<void> save(Ammunition a) async => _put(a.copyWith(updatedAt: _now()));

  @override
  Future<void> delete(String id) async {
    final a = _rows[id];
    if (a == null || a.deletedAt != null) return;
    final now = _now();
    _put(a.copyWith(deletedAt: () => now, updatedAt: now));
  }

  @override
  Future<void> restore(String id) async {
    final a = _rows[id];
    if (a == null || a.deletedAt == null) return;
    _put(a.copyWith(deletedAt: () => null, updatedAt: _now()));
  }
}

class FakeSightRecordRepository implements SightRecordRepository {
  FakeSightRecordRepository({DateTime Function()? now})
    : _now = now ?? _realNow;

  final DateTime Function() _now;
  final _changes = _Changes();
  final _rows = <String, SightRecord>{};

  List<SightRecord> _live(String rifleId) =>
      _rows.values
          .where((r) => r.deletedAt == null && r.rifleId == rifleId)
          .toList()
        ..sort((a, b) {
          final shot = b.recordedAt.compareTo(a.recordedAt);
          return shot != 0 ? shot : b.createdAt.compareTo(a.createdAt);
        });

  @override
  Stream<List<SightRecord>> watchForRifle(String rifleId) =>
      _changes.watch(() => _live(rifleId));

  @override
  Future<({SightRecord record, bool otherAmmunition})?> current({
    required String rifleId,
    String? ammunitionId,
    required Distance distance,
  }) async => currentSightRecord(
    _live(
      rifleId,
    ).where((r) => Distance(r.distanceValue, r.distanceUnit) == distance),
    ammunitionId,
  );

  void _put(SightRecord r) {
    _rows[r.id] = r;
    _changes.notify();
  }

  @override
  Future<void> add(SightRecord r) async {
    if (_rows.containsKey(r.id)) throw StateError('duplicate id ${r.id}');
    _put(r);
  }

  @override
  Future<void> delete(String id) async {
    final r = _rows[id];
    if (r == null || r.deletedAt != null) return;
    final now = _now();
    _put(r.copyWith(deletedAt: () => now, updatedAt: now));
  }

  @override
  Future<void> restore(String id) async {
    final r = _rows[id];
    if (r == null || r.deletedAt == null) return;
    _put(r.copyWith(deletedAt: () => null, updatedAt: _now()));
  }
}

class FakeSettingsRepository implements SettingsRepository {
  final _changes = _Changes();
  var _value = const AppSettings();

  @override
  Stream<AppSettings> watch() => _changes.watch(() => _value);

  @override
  Future<void> save(AppSettings s) async {
    _value = s;
    _changes.notify();
  }
}

class FakeSnapshotStore implements SnapshotStore {
  int taken = 0;
  Object? failWith;

  @override
  Future<void> take() async {
    if (failWith case final error?) throw error;
    taken++;
  }
}
