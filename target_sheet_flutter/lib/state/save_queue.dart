/// Ordered series writes (docs/spec/03-data-model.md section 4).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../data/repositories/series_repository.dart';
import 'providers.dart';

/// Drives the "Not saved" banner; its button calls [SaveQueue.retry].
enum SaveState { saved, saving, failed }

/// A null series deletes it.
typedef PendingWrite = ({String id, Series? series});

final saveStateProvider = NotifierProvider<SaveQueue, SaveState>(SaveQueue.new);

class SaveQueue extends Notifier<SaveState> {
  final _pending = <PendingWrite>[];
  Future<void> _tail = Future.value();

  @override
  SaveState build() => SaveState.saved;

  /// Writes not yet in the database, oldest first.
  List<PendingWrite> get pending => List.unmodifiable(_pending);

  void save(Series s) => _add((id: s.id, series: s));
  void delete(String id) => _add((id: id, series: null));

  /// Completes when the writes asked for so far have succeeded or failed.
  Future<void> settle() => _tail;

  Future<void> retry() {
    // Read now: the write must run even if the provider is gone by then.
    final repository = ref.read(seriesRepositoryProvider);
    return _tail = _tail.then((_) => _write(repository));
  }

  void _add(PendingWrite write) {
    _pending.add(write);
    // A failure stays on show until everything has been saved.
    if (state != SaveState.failed) state = SaveState.saving;
    retry();
  }

  /// A write stays queued until it succeeds, so nothing is dropped.
  Future<void> _write(SeriesRepository repository) async {
    while (_pending.isNotEmpty) {
      final (:id, :series) = _pending.first;
      try {
        await (series == null
            ? repository.deleteSeries(id)
            : repository.saveSeries(series));
      } catch (_) {
        if (ref.mounted) state = SaveState.failed;
        return;
      }
      _pending.removeAt(0);
    }
    if (ref.mounted) state = SaveState.saved;
  }
}
