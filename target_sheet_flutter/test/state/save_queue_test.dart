import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/state/save_queue.dart';
import 'package:target_sheet/state/session.dart';
import 'package:targetsheet_core/core.dart';

import '../data/fakes/fake_repositories.dart';
import 'support.dart';

/// Records the order of writes; the first one is slow.
class SlowFirst extends FakeSeriesRepository {
  final written = <int>[];
  var _first = true;

  @override
  Future<void> saveSeries(Series s) async {
    if (_first) {
      _first = false;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    written.add(s.shots.length);
    await super.saveSeries(s);
  }
}

void main() {
  late Harness h;

  setUp(() async {
    h = Harness();
    await h.load();
  });

  test('writes run in order', () async {
    final repo = SlowFirst();
    h = Harness(series: repo);
    await h.load();
    await h.start();
    h.session.logValue('V');
    h.session.logValue('5');
    expect(h.saveState, SaveState.saving);
    await h.queue.settle();
    expect(repo.written, [0, 1, 2]);
    expect(h.saveState, SaveState.saved);
  });

  test('a failed write stays failed until a retry saves everything', () async {
    await h.start();
    await h.queue.settle();
    final id = h.open.id;
    h.series.failWith = Exception('disk full');

    h.session.logValue('V');
    await h.queue.settle();
    expect(h.saveState, SaveState.failed);
    expect(h.open.shots, hasLength(1));

    await h.queue.retry();
    expect(h.saveState, SaveState.failed);

    h.saveStates.clear();
    h.session.logValue('5');
    await h.queue.settle();
    expect(h.saveStates, isEmpty, reason: 'the banner must not flicker');
    expect((await h.series.byId(id))!.shots, isEmpty);

    h.series.failWith = null;
    await h.queue.retry();
    expect(h.saveState, SaveState.saved);
    expect((await h.series.byId(id))!.shots, hasLength(2));
  });

  test('the next action also retries', () async {
    await h.start();
    h.series.failWith = Exception('disk full');
    h.session.logValue('V');
    await h.queue.settle();
    h.series.failWith = null;
    h.session.logValue('5');
    await h.expectSaved();
  });

  test('unsaved finish and discard are written on retry', () async {
    h.series.failWith = Exception('disk full');
    await h.start();
    final first = h.open.id;
    h.session.logValue('V');
    h.session.finish();
    await h.start();
    final second = h.open.id;
    h.session.discard();
    await h.queue.settle();
    expect(h.saveState, SaveState.failed);

    h.series.failWith = null;
    await h.queue.retry();
    expect((await h.series.byId(first))!.status, SeriesStatus.finished);
    expect((await h.series.byId(first))!.shots, hasLength(1));
    expect((await h.series.byId(second))!.deletedAt, isNotNull);
  });

  test('unsaved shots are not lost by editing another series', () async {
    await h.start();
    final done = h.open.id;
    h.session.finish();
    await h.start();
    await h.queue.settle();
    h.series.failWith = Exception('disk full');
    h.session.logValue('V');
    final current = h.open;

    await h.session.openForEdit(done);
    h.session.logValue('4');
    await h.session.closeEdit();
    expect(h.open, current);
    await h.session.openForEdit(done);
    expect(h.open.shots, hasLength(1));
    await h.session.closeEdit();

    h.container.invalidate(seriesSessionProvider);
    await h.load();
    expect(h.open, current);
    await expectLater(h.start(), throwsStateError);
  });
}
