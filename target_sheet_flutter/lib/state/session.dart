/// The one open series (docs/spec/05-architecture.md section 4). Rules live in
/// core; this only coordinates them and saves the result.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';
import 'package:uuid/uuid.dart';

import '../data/db/database.dart' show utcNow;
import 'providers.dart';
import 'save_queue.dart';

/// The series in progress, or a finished one opened for editing. Loading it
/// resumes the series in progress.
final seriesSessionProvider = AsyncNotifierProvider<SeriesSession, Series?>(
  SeriesSession.new,
);

class SeriesSession extends AsyncNotifier<Series?> {
  final _undo = <Series>[];
  final _redo = <Series>[];

  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  @override
  Future<Series?> build() {
    _undo.clear();
    _redo.clear();
    return _inProgress();
  }

  /// Throws [StateError] if a series is already in progress: finish or discard
  /// it first.
  Future<void> start({
    required EntryMode mode,
    required String faceId,
    required TargetSystem targetSystem,
    required int countingShots,
    required int convertibleSighters,
    Rifle? rifle,
    String? ammunitionId,
    DateTime? shotAt,
  }) async {
    await future;
    final face = _face(faceId);
    if (await _inProgress() != null) _refuseSecond();
    // A past shoot starts not set (02 section 9).
    final record = mode == EntryMode.live && rifle != null
        ? (await ref
                  .read(sightRecordRepositoryProvider)
                  .current(
                    rifleId: rifle.id,
                    ammunitionId: ammunitionId,
                    distance: face.distance,
                  ))
              ?.record
        : null;
    if (!ref.mounted) return;
    // Another start may have finished while this one was waiting.
    if (state.value?.status == SeriesStatus.inProgress) _refuseSecond();

    final now = utcNow();
    final series = Series(
      id: const Uuid().v4(),
      createdAt: now,
      updatedAt: now,
      status: SeriesStatus.inProgress,
      entryMode: mode,
      shotAt: shotAt ?? now,
      faceId: face.id,
      faceLabel: face.label,
      distanceValue: face.distance.value,
      distanceUnit: face.distance.unit,
      targetSystem: targetSystem,
      gaugeMm: defaultGaugeMm(
        face.body,
        targetSystem,
        bulletMm: rifle?.bulletDiameterMm,
      ),
      clicksPerMoa: rifle?.clicksPerMoa ?? 4,
      convertibleSighters: convertibleSighters,
      countingShots: countingShots,
      rifleId: rifle?.id,
      ammunitionId: ammunitionId,
      currentElevMoa: record?.elevationMoa,
      currentWindMoa: record?.windZeroMoa,
    );
    _switchTo(series);
    _queue.save(series);
  }

  /// Null, and nothing logged, when the series is complete.
  Shot? logShot(ModelPoint position, {bool extraSighter = false}) => _log(
    extraSighter,
    (s, shot) => shot.copyWith(
      xMm: () => position.xMm,
      yMm: () => position.yMm,
      computedZone: () => computeZone(position, _face(s.faceId), s.gaugeMm),
    ),
  );

  /// As [logShot], for a signalled value with no position.
  Shot? logValue(String zone, {bool extraSighter = false}) =>
      _log(extraSighter, (_, shot) => shot.copyWith(signalledZone: () => zone));

  /// Replaces the shot with the same id. The computed zone is worked out again
  /// only if the shot moved; the one passed in is ignored.
  void updateShot(Shot shot) {
    final s = _open;
    final old = s.shots.firstWhere((x) => x.id == shot.id);
    final x = shot.xMm, y = shot.yMm;
    if ((x == null) != (y == null) ||
        (x == null && shot.signalledZone == null)) {
      throw ArgumentError('A shot needs a position or a value');
    }
    var next = shot.copyWith(
      computedZone: () {
        if (x == old.xMm && y == old.yMm) return old.computedZone;
        if (x == null || y == null) return null;
        return computeZone(ModelPoint(x, y), _face(s.faceId), s.gaugeMm);
      },
    );
    if (next == old) return;
    next = next.copyWith(updatedAt: utcNow());
    _change(
      s.copyWith(shots: [for (final e in s.shots) e.id == shot.id ? next : e]),
    );
  }

  void deleteShot(String shotId) {
    final s = _open;
    final gone = s.shots.firstWhere((x) => x.id == shotId);
    final now = utcNow();
    var seq = 0;
    _change(
      s.copyWith(
        // The choice is offered again (02 section 4).
        conversion: gone.kind == ShotKind.sighter ? () => null : null,
        shots: [
          for (final shot in s.shots)
            if (shot.id != shotId)
              shot.seq == seq++
                  ? shot
                  : shot.copyWith(seq: seq - 1, updatedAt: now),
        ],
      ),
    );
  }

  /// The setting for the next shot; null is not set.
  void setSight({required double? wind, required double? elev}) => _change(
    _open.copyWith(currentWindMoa: () => wind, currentElevMoa: () => elev),
  );

  void setConversion(Conversion conversion) {
    final s = _open;
    if (!conversionOptions(s).contains(conversion)) {
      throw ArgumentError('$conversion is not available');
    }
    _change(s.copyWith(conversion: () => conversion));
  }

  /// "Go to score".
  void skipSighters() => _change(_open.copyWith(sightersDone: true));

  void undo() => _step(_undo, _redo);
  void redo() => _step(_redo, _undo);

  /// Changing [rifle] updates the clicks but not the gauge. Changing
  /// [targetSystem] updates the gauge and the computed zones; ask first.
  Future<void> updateDetails({
    DateTime? shotAt,
    String? title,
    String? location,
    String? targetNumber,
    String? aperture,
    String? notes,
    String? conditionsJson,
    Rifle? Function()? rifle,
    String? Function()? ammunitionId,
    TargetSystem? targetSystem,
    int? countingShots,
    int? convertibleSighters,
  }) async {
    var s = _open;
    final newRifle = rifle?.call();
    double? gauge;
    if (targetSystem != null && targetSystem != s.targetSystem) {
      final id = s.id;
      final body = _face(s.faceId).body;
      final used = rifle != null ? newRifle : await _rifle(s.rifleId);
      // Another series may have been opened while waiting.
      if (!ref.mounted || state.value?.id != id) return;
      s = _open;
      gauge = defaultGaugeMm(
        body,
        targetSystem,
        bulletMm: used?.bulletDiameterMm,
      );
    }
    final fired = s.shots.where((x) => x.kind == ShotKind.sighter).length;
    if (convertibleSighters != null && convertibleSighters < fired) {
      throw ArgumentError('$fired sighters have been fired');
    }
    var next = s.copyWith(
      shotAt: shotAt,
      title: title,
      location: location,
      targetNumber: targetNumber,
      aperture: aperture,
      notes: notes,
      conditionsJson: conditionsJson,
      rifleId: rifle == null ? null : () => newRifle?.id,
      clicksPerMoa: newRifle?.clicksPerMoa,
      ammunitionId: ammunitionId,
      targetSystem: targetSystem,
      gaugeMm: gauge,
      countingShots: countingShots,
      convertibleSighters: convertibleSighters,
    );
    if (next.gaugeMm != s.gaugeMm) next = _rescored(next, _face(s.faceId));
    if (next.conversion != null &&
        !conversionOptions(next).contains(next.conversion)) {
      next = next.copyWith(conversion: () => null);
    }
    _change(next);
  }

  /// Computes the zones again; signalled values stay. Ask first if the series
  /// has shots.
  Future<void> changeFace(String faceId) async {
    var s = _open;
    if (faceId == s.faceId) return;
    final face = _face(faceId);
    var gauge = s.gaugeMm;
    // The gauge belongs to the body, so it stays unless the body changes.
    if (faceById(s.faceId)?.body != face.body) {
      final id = s.id;
      final rifle = await _rifle(s.rifleId);
      if (!ref.mounted || state.value?.id != id) return;
      s = _open;
      gauge = defaultGaugeMm(
        face.body,
        s.targetSystem,
        bulletMm: rifle?.bulletDiameterMm,
      );
    }
    _change(
      _rescored(
        s.copyWith(
          faceId: face.id,
          faceLabel: face.label,
          distanceValue: face.distance.value,
          distanceUnit: face.distance.unit,
          gaugeMm: gauge,
        ),
        face,
      ),
    );
  }

  /// Saves the series in progress as finished and closes it, at once. The
  /// future completes when it has also been counted towards the next export.
  Future<void> finish() {
    final s = _openInProgress;
    _switchTo(null);
    _queue.save(s.copyWith(status: SeriesStatus.finished));
    return _countFinished();
  }

  /// Deletes the series in progress. It can be restored.
  void discard() {
    final s = _openInProgress;
    _switchTo(null);
    _queue.delete(s.id);
  }

  /// Opens a finished series. The one in progress stays in the database.
  Future<void> openForEdit(String id) async {
    await future;
    final series = await _load(id);
    if (!ref.mounted) return;
    if (series == null ||
        series.deletedAt != null ||
        series.status != SeriesStatus.finished) {
      throw StateError('No finished series $id');
    }
    _switchTo(series);
  }

  /// Goes back to the series in progress, if there is one.
  Future<void> closeEdit() async {
    await future;
    if (state.value?.status == SeriesStatus.inProgress) return;
    final series = await _inProgress();
    if (!ref.mounted) return;
    _switchTo(series);
  }

  /// The count only times the backup reminder, so its failure is ignored.
  Future<void> _countFinished() async {
    final repository = ref.read(settingsRepositoryProvider);
    await _queue.settle();
    try {
      final settings = await repository.watch().first;
      await repository.save(
        settings.copyWith(seriesSinceExport: settings.seriesSinceExport + 1),
      );
    } catch (_) {}
  }

  SaveQueue get _queue => ref.read(saveStateProvider.notifier);

  Series get _open => state.value ?? (throw StateError('No series is open'));

  Series get _openInProgress {
    final s = _open;
    if (s.status != SeriesStatus.inProgress) {
      throw StateError('The open series is already finished');
    }
    return s;
  }

  Never _refuseSecond() => throw StateError('A series is already in progress');

  /// The series in progress, counting writes that have not succeeded yet, so
  /// that unsaved shots are never replaced by what the database holds.
  Future<Series?> _inProgress() async {
    await _queue.settle();
    final stored = await ref
        .read(seriesRepositoryProvider)
        .watchInProgress()
        .first;
    final latest = <String, Series?>{
      ?stored?.id: stored,
      for (final write in _queue.pending) write.id: write.series,
    };
    return latest.values
        .where((s) => s?.status == SeriesStatus.inProgress)
        .firstOrNull;
  }

  /// As [_inProgress], for any series.
  Future<Series?> _load(String id) async {
    await _queue.settle();
    final unsaved = _queue.pending.where((w) => w.id == id).lastOrNull;
    if (unsaved != null) return unsaved.series;
    return ref.read(seriesRepositoryProvider).byId(id);
  }

  Future<Rifle?> _rifle(String? id) async =>
      id == null ? null : ref.read(rifleRepositoryProvider).byId(id);

  /// Opening, starting and closing a series empty the history, so undo can
  /// never un-finish one.
  void _switchTo(Series? series) {
    _undo.clear();
    _redo.clear();
    state = AsyncData(series);
  }

  void _show(Series series) {
    state = AsyncData(series);
    _queue.save(series);
  }

  void _change(Series next) {
    final s = _open;
    if (next == s) return;
    _undo.add(s);
    _redo.clear();
    _show(next);
  }

  void _step(List<Series> from, List<Series> to) {
    if (from.isEmpty) return;
    to.add(_open);
    _show(from.removeLast());
  }

  Shot? _log(bool extraSighter, Shot Function(Series, Shot) fill) {
    final s = _open;
    final kind = extraSighter ? ShotKind.extraSighter : nextShotKind(s);
    if (kind == null) return null;
    final now = utcNow();
    final shot = fill(
      s,
      Shot(
        id: const Uuid().v4(),
        createdAt: now,
        updatedAt: now,
        seriesId: s.id,
        seq: s.shots.isEmpty ? 0 : s.shots.last.seq + 1,
        kind: kind,
        windMoa: s.currentWindMoa,
        elevMoa: s.currentElevMoa,
      ),
    );
    final scoring = kind == ShotKind.scoring;
    // Live, the first scoring shot answers an open conversion choice.
    final chooseNone =
        scoring &&
        s.entryMode == EntryMode.live &&
        s.conversion == null &&
        !s.shots.any((x) => x.kind == ShotKind.scoring);
    _change(
      s.copyWith(
        shots: [...s.shots, shot],
        sightersDone: scoring ? true : null,
        conversion: chooseNone ? () => Conversion.none : null,
      ),
    );
    return shot;
  }

  static TargetFace _face(String id) =>
      faceById(id) ?? (throw ArgumentError.value(id, 'faceId', 'Unknown face'));

  static Series _rescored(Series s, TargetFace face) {
    final now = utcNow();
    return s.copyWith(
      shots: [
        for (final shot in s.shots) _rescoredShot(shot, face, s.gaugeMm, now),
      ],
    );
  }

  static Shot _rescoredShot(
    Shot shot,
    TargetFace face,
    double gaugeMm,
    DateTime now,
  ) {
    final x = shot.xMm, y = shot.yMm;
    if (x == null || y == null) return shot;
    final zone = computeZone(ModelPoint(x, y), face, gaugeMm);
    return zone == shot.computedZone
        ? shot
        : shot.copyWith(computedZone: () => zone, updatedAt: now);
  }
}
