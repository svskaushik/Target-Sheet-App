import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  late Plot plot;

  Future<void> open(
    WidgetTester tester, {
    EntryMode mode = EntryMode.live,
    int countingShots = 10,
    AppSettings? settings,
  }) async {
    plot = Plot(tester);
    if (settings != null) await plot.set(settings);
    await plot.start(mode: mode, countingShots: countingShots);
    await plot.pump();
  }

  Future<Series> stored(String id) async => (await plot.series.byId(id))!;

  testWidgets('the sheet shows the result and saves number and notes', (
    tester,
  ) async {
    await open(tester, countingShots: 2);
    plot.session.setSight(wind: 0, elev: 11);
    plot.session.skipSighters();
    final moa = plot.face.distance.mmPerMoa;
    plot.session.logShot(ModelPoint.zero);
    plot.session.logShot(ModelPoint(moa, 0));
    await tester.pumpAndSettle();
    final id = plot.open.id;
    final total = totalOf(plot.open);

    await plot.tapText('Done');
    expect(find.text('${total.points}.${total.v} · 2 of 2'), findsWidgets);
    expect(find.text('V count 1'), findsOneWidget);
    expect(find.text('Group, sight changes removed: 1.00 MOA'), findsOneWidget);
    expect(find.textContaining('Finish anyway?'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextField, 'Target number'),
      '7',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Notes'), 'Good');
    await plot.tapText('Finish');

    final s = await stored(id);
    expect(s.status, SeriesStatus.finished);
    expect(s.targetNumber, '7');
    expect(s.notes, 'Good');
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('missing shots: keep shooting is the main button', (
    tester,
  ) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);
    await plot.tapText('Done');
    expect(find.text('0 of 10 shots logged. Finish anyway?'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Keep shooting'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Finish'), findsNothing);
    await plot.tapText('Keep shooting');
    expect(plot.open.status, SeriesStatus.inProgress);
    final id = plot.open.id;
    await plot.tapText('Done');
    await plot.tapText('Finish');
    expect((await stored(id)).status, SeriesStatus.finished);
  });

  testWidgets('a past shoot is asked about conversion', (tester) async {
    await open(tester, mode: EntryMode.after, countingShots: 3);
    for (final zone in ['V', '4', '5']) {
      plot.session.logValue(zone);
    }
    await tester.pumpAndSettle();
    final id = plot.open.id;
    await plot.tapText('Done');
    expect(find.text('1 of 3 shots logged. Finish anyway?'), findsOneWidget);
    await plot.tap(find.text('A+B').last);
    expect(find.textContaining('Finish anyway?'), findsNothing);
    await plot.tapText('Finish');
    expect((await stored(id)).conversion, Conversion.both);
  });

  testWidgets('a finished series is edited and left with Done', (tester) async {
    plot = Plot(tester);
    await plot.start();
    plot.session.logValue('5');
    final old = plot.open.id;
    await plot.real(plot.session.finish);
    await plot.start(faceId: 'icfra-tr-500y@2024');
    final current = plot.open.id;
    await plot.real(() => plot.session.openForEdit(old));
    await plot.pump();
    expect(plot.awake, isEmpty);
    await plot.tapText('More');
    expect(find.text('Discard series'), findsNothing);
    await plot.dismiss();
    await plot.tapText('Done');
    expect(find.text('Finish'), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(plot.open.id, current);
  });

  group('screen awake', () {
    testWidgets('on while showing; released in background and on leaving', (
      tester,
    ) async {
      await open(tester);
      expect(plot.awake, [true]);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(plot.awake, [true, false]);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      expect(plot.awake, [true, false, true]);
      await plot.tap(find.byTooltip('Back'));
      expect(plot.awake, [true, false, true, false]);
      expect(plot.openOrNull, isNotNull);
    });

    testWidgets('released on finishing', (tester) async {
      await open(tester);
      await plot.tapText('Done');
      await plot.tapText('Finish');
      expect(plot.awake, [true, false]);
    });

    testWidgets('can be turned off', (tester) async {
      await open(tester, settings: const AppSettings(keepAwake: false));
      expect(plot.awake, isEmpty);
    });

    testWidgets('not for a past shoot', (tester) async {
      await open(tester, mode: EntryMode.after);
      expect(plot.awake, isEmpty);
    });
  });
}
