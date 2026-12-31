import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/features/plot/finish/save_elevation.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/fakes/fake_repositories.dart';
import '../shoot/support.dart' show shoot, t0;
import 'support.dart';

class _FullOnce extends FakeSightRecordRepository {
  bool full = true;

  @override
  Future<void> add(SightRecord r) async {
    if (full) {
      full = false;
      throw StateError('full');
    }
    await super.add(r);
  }
}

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

  group('saving the elevation', () {
    const offer = 'Save 11 as your 600y elevation?';

    /// Two sighters in the middle on elevation 11 and 2 left: an average
    /// corrected elevation of 11 and wind of 2 left.
    Future<String> fire(
      WidgetTester tester, {
      EntryMode mode = EntryMode.live,
      AppSettings? settings,
      bool withRifle = true,
      bool withSights = true,
    }) async {
      plot = Plot(tester);
      if (settings != null) await plot.set(settings);
      await plot.start(mode: mode, rifle: withRifle ? rifle('r1') : null);
      await plot.pump();
      if (withSights) plot.session.setSight(wind: -2, elev: 11);
      plot.session.logShot(ModelPoint.zero);
      plot.session.logShot(ModelPoint.zero);
      await tester.pumpAndSettle();
      await plot.settle();
      return plot.open.id;
    }

    Future<List<SightRecord>> records(WidgetTester tester) async =>
        (await tester.runAsync(() => plot.sights.watchForRifle('r1').first))!;

    testWidgets('saves the elevation, never the day\'s wind', (tester) async {
      final id = await fire(tester);
      await plot.tapText('Done');
      expect(find.text(offer), findsOneWidget);
      await plot.tapText('Save');
      final saved = (await records(tester)).single;
      expect(saved.elevationMoa, 11);
      expect(saved.windZeroMoa, 0);
      expect(saved.distanceValue, 600);
      expect(saved.distanceUnit, DistanceUnit.yd);
      expect(saved.ammunitionId, isNull);
      expect(saved.sourceSeriesId, id);
      expect(saved.recordedAt, plot.open.shotAt);
      expect(find.text(offer), findsNothing);
      expect(find.text('Saved 11 as your 600y elevation.'), findsOneWidget);
      expect(find.textContaining('wind'), findsNothing);

      // Opening the sheet again does not ask again.
      await plot.tapText('Keep shooting');
      await plot.tapText('Done');
      expect(find.text(offer), findsNothing);
      expect(await records(tester), hasLength(1));
    });

    testWidgets('keeps the wind zero already saved', (tester) async {
      plot = Plot(tester);
      await plot.sights.add(record('old', elev: 10, wind: -0.5));
      await plot.start(rifle: rifle('r1'));
      await plot.pump();
      plot.session.setSight(wind: -2, elev: 11);
      plot.session.logShot(ModelPoint.zero);
      plot.session.logShot(ModelPoint.zero);
      await plot.settle();
      await plot.tapText('Done');
      await plot.tapText('Save');
      final saved = (await records(tester)).firstWhere((r) => r.id != 'old');
      expect(saved.windZeroMoa, -0.5);
    });

    testWidgets('Not now saves nothing', (tester) async {
      await fire(tester);
      await plot.tapText('Done');
      await plot.tapText('Not now');
      expect(find.text(offer), findsNothing);
      expect(await records(tester), isEmpty);
    });

    testWidgets('a past shoot is offered it too', (tester) async {
      await fire(tester, mode: EntryMode.after);
      await plot.tapText('Done');
      expect(find.text(offer), findsOneWidget);
    });

    testWidgets('hidden without a rifle', (tester) async {
      await fire(tester, withRifle: false);
      await plot.tapText('Done');
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('hidden without recorded settings', (tester) async {
      await fire(tester, withSights: false);
      await plot.tapText('Done');
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('hidden when the rifle has been deleted', (tester) async {
      await fire(tester);
      await plot.rifles.delete('r1');
      await plot.tapText('Done');
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('quiet mode shows no suggestion, on the plot or here', (
      tester,
    ) async {
      await fire(
        tester,
        settings: const AppSettings(quietMode: true, suggestWind: true),
      );
      expect(find.textContaining('Suggested'), findsNothing);
      await plot.tapText('Done');
      expect(find.text('Save'), findsNothing);
      expect(find.textContaining('as your'), findsNothing);
    });
  });

  testWidgets('a failed save is said and can be tried again', (tester) async {
    final rifles = FakeRifleRepository();
    await rifles.save(rifle('r1'));
    final sights = _FullOnce();
    final series = shoot('s', status: SeriesStatus.inProgress).copyWith(
      shots: [
        for (var i = 0; i < 2; i++)
          Shot(
            id: '$i',
            createdAt: t0,
            updatedAt: t0,
            seriesId: 's',
            seq: i,
            kind: ShotKind.scoring,
            xMm: 0,
            yMm: 0,
            computedZone: 'V',
            elevMoa: 11,
            windMoa: 0,
          ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          rifleRepositoryProvider.overrideWithValue(rifles),
          sightRecordRepositoryProvider.overrideWithValue(sights),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(body: SaveElevation(series: series)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Not saved. Storage may be full.'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved 11 as your 600y elevation.'), findsOneWidget);
  });

  testWidgets('a stylus taps into the target number', (tester) async {
    await open(tester);
    await plot.tapText('Done');
    final field = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Target number'),
    );
    expect(field.stylusHandwritingEnabled, isFalse);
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
