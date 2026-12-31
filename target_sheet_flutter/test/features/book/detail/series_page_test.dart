import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/features/book/detail/series_page.dart';
import 'package:target_sheet/features/plot/shot_table.dart';
import 'package:target_sheet/rendering/graphs/shot_graph.dart';
import 'package:target_sheet/rendering/target/target_view.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/state/save_queue.dart';
import 'package:target_sheet/state/session.dart';
import 'package:target_sheet/ui/theme.dart';
import 'package:targetsheet_core/core.dart';

import '../../../data/fakes/fake_repositories.dart';
import '../../../state/support.dart' show icfra600, record, rifle, t0;

final moa = faceById(icfra600)!.distance.mmPerMoa;

/// Two shots 1 MOA apart in height on sights 1 MOA apart: 1.00 MOA as shot,
/// nothing with the sight change removed, both corrected to elevation 11.
Series finished({
  String id = 's1',
  String faceId = icfra600,
  String? rifleId = 'r1',
  SeriesStatus status = SeriesStatus.finished,
  String conditions = '{"v":1,"windFrom":3,"flag":2,"light":"bright"}',
  int shots = 2,
}) {
  Shot shot(int i) => Shot(
    id: '$id-$i',
    createdAt: t0,
    updatedAt: t0,
    seriesId: id,
    seq: i,
    kind: ShotKind.scoring,
    xMm: 0,
    yMm: i.isOdd ? moa : 0,
    computedZone: i.isOdd ? '5' : 'V',
    windMoa: 0,
    elevMoa: i.isOdd ? 12 : 11,
  );
  return Series(
    id: id,
    createdAt: t0,
    updatedAt: t0,
    status: status,
    entryMode: EntryMode.live,
    shotAt: t0,
    faceId: faceId,
    faceLabel: '600y ICFRA',
    distanceValue: 600,
    distanceUnit: DistanceUnit.yd,
    targetSystem: TargetSystem.handMarked,
    gaugeMm: 7.82,
    clicksPerMoa: 4,
    convertibleSighters: 0,
    countingShots: 10,
    sightersDone: true,
    rifleId: rifleId,
    notes: 'Held well',
    location: 'Bisley',
    conditionsJson: conditions,
    shots: [for (var i = 0; i < shots; i++) shot(i)],
  );
}

class Page {
  Page(this.tester) {
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        seriesRepositoryProvider.overrideWithValue(series),
        rifleRepositoryProvider.overrideWithValue(rifles),
        ammunitionRepositoryProvider.overrideWithValue(ammunition),
        sightRecordRepositoryProvider.overrideWithValue(sights),
        settingsRepositoryProvider.overrideWithValue(settings),
      ],
    );
  }

  final WidgetTester tester;
  final series = FakeSeriesRepository();
  final rifles = FakeRifleRepository();
  final ammunition = FakeAmmunitionRepository();
  final sights = FakeSightRecordRepository();
  final settings = FakeSettingsRepository();
  late final ProviderContainer container;
  int edits = 0;

  Series? get open => container.read(seriesSessionProvider).value;

  Future<void> pump({
    String id = 's1',
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: lightTheme,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: app!,
          ),
          home: SeriesPage(seriesId: id, onEdit: () => edits++),
        ),
      ),
    );
    await settle();
  }

  /// Reading a stream's first value only completes outside the fake clock.
  Future<void> settle() async {
    for (var i = 0; i < 2; i++) {
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await settle();
  }
}

void main() {
  late Page page;

  Future<void> open(WidgetTester tester, {Series? series}) async {
    page = Page(tester);
    await page.rifles.save(rifle('r1'));
    await page.series.saveSeries(series ?? finished());
    await page.pump();
  }

  testWidgets('shows the result of a finished series', (tester) async {
    await open(tester);
    expect(find.text('10.1 · 2 of 10'), findsOneWidget);
    expect(find.text('600y ICFRA'), findsWidgets);
    expect(find.byType(TargetView), findsOneWidget);
    expect(find.byType(ShotGraph), findsNWidgets(2));
    expect(find.byType(ShotTable), findsOneWidget);
    expect(find.text('Rifle: r1'), findsOneWidget);
    expect(find.text('Location: Bisley'), findsOneWidget);
    expect(find.text('Held well'), findsOneWidget);
    expect(find.text('Wind from 3 o\'clock'), findsOneWidget);
    expect(find.text('Flag 2'), findsOneWidget);
    expect(find.text('Light: bright'), findsOneWidget);
    expect(find.text('Average corrected'), findsOneWidget);
    expect(find.text('Elevation 11 · Wind 0'), findsOneWidget);
    expect(find.textContaining('Suggested'), findsNothing);
  });

  testWidgets('group size in both views, in MOA and mm', (tester) async {
    await open(tester);
    expect(find.text('Extreme spread: 0.00 MOA'), findsOneWidget);
    await page.tap('As shot');
    expect(find.text('Extreme spread: 1.00 MOA'), findsOneWidget);
    expect(find.text('Mean radius: 0.50 MOA'), findsOneWidget);
    expect(find.text('Height: 1.00 MOA'), findsOneWidget);
    expect(find.text('Width: 0.00 MOA'), findsOneWidget);
    await page.tap('mm');
    expect(
      find.text('Extreme spread: ${moa.toStringAsFixed(0)} mm'),
      findsOneWidget,
    );
  });

  testWidgets('one shot has no group size or average', (tester) async {
    await open(tester, series: finished(shots: 1));
    expect(find.text('Needs two plotted shots.'), findsNWidgets(2));
    expect(find.text('Save sight setting'), findsNothing);
  });

  testWidgets('Edit opens it in the session, still finished', (tester) async {
    await open(tester);
    await page.tap('Edit');
    expect(page.edits, 1);
    expect(page.open!.id, 's1');
    expect(page.open!.status, SeriesStatus.finished);

    page.container.read(seriesSessionProvider.notifier).logValue('3');
    await page.settle();
    expect(find.text('13.1 · 3 of 10'), findsOneWidget);
    expect((await page.series.byId('s1'))!.status, SeriesStatus.finished);
  });

  testWidgets('saves the average corrected elevation', (tester) async {
    page = Page(tester);
    await page.rifles.save(rifle('r1'));
    await page.sights.add(record('old', elev: 9, wind: -0.5));
    await page.series.saveSeries(finished());
    await page.pump();

    await page.tap('Save sight setting');
    expect(find.text('Saved 11 as your 600y elevation.'), findsOneWidget);
    expect(find.text('Save sight setting'), findsNothing);
    final records = (await tester.runAsync(
      () => page.sights.watchForRifle('r1').first,
    ))!;
    final saved = records.singleWhere((r) => r.id != 'old');
    expect(saved.elevationMoa, 11);
    // The day's wind is never saved as the zero.
    expect(saved.windZeroMoa, -0.5);
    expect(saved.distanceValue, 600);
    expect(saved.distanceUnit, DistanceUnit.yd);
    expect(saved.sourceSeriesId, 's1');
    expect(saved.recordedAt, t0);
  });

  testWidgets('no rifle, no sight setting to save', (tester) async {
    await open(tester, series: finished(rifleId: null));
    expect(find.text('Elevation 11 · Wind 0'), findsOneWidget);
    expect(find.text('Save sight setting'), findsNothing);
  });

  testWidgets('a deleted rifle is named and takes no setting', (tester) async {
    page = Page(tester);
    await page.rifles.save(rifle('r1'));
    await page.rifles.delete('r1');
    await page.series.saveSeries(finished());
    await page.pump();
    expect(find.text('Rifle: r1 (deleted)'), findsOneWidget);
    expect(find.text('Save sight setting'), findsNothing);
  });

  testWidgets('Delete, then Undo brings every shot back', (tester) async {
    await open(tester);
    await page.tap('Delete');
    expect((await page.series.byId('s1'))!.deletedAt, isNotNull);
    expect(find.text('Series deleted.'), findsOneWidget);
    await page.tap('Undo');
    final back = (await page.series.byId('s1'))!;
    expect(back.deletedAt, isNull);
    expect(back.shots, hasLength(2));
    expect(find.text('10.1 · 2 of 10'), findsOneWidget);
  });

  testWidgets('Delete closes it in the session first', (tester) async {
    page = Page(tester);
    await page.series.saveSeries(finished());
    await page.series.saveSeries(
      finished(id: 's2', status: SeriesStatus.inProgress),
    );
    await page.pump();
    await page.tap('Edit');
    await page.tap('Delete');
    expect(page.open!.id, 's2');
    expect((await page.series.byId('s1'))!.deletedAt, isNotNull);
  });

  testWidgets('a failed delete says so and can be tried again', (tester) async {
    await open(tester);
    page.series.failWith = StateError('full');
    await page.tap('Delete');
    expect(find.textContaining('Not saved'), findsOneWidget);
    page.series.failWith = null;
    await page.tap('Try again');
    expect(page.container.read(saveStateProvider), SaveState.saved);
    expect((await page.series.byId('s1'))!.deletedAt, isNotNull);
  });

  testWidgets('an unknown target is read-only and keeps scores', (
    tester,
  ) async {
    await open(tester, series: finished(faceId: 'future@2030'));
    expect(
      find.text(
        'This series uses a target this version does not know. '
        'Scores are kept.',
      ),
      findsOneWidget,
    );
    expect(find.text('10.1 · 2 of 10'), findsOneWidget);
    expect(find.byType(ShotTable), findsOneWidget);
    expect(find.byType(TargetView), findsNothing);
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Save sight setting'), findsNothing);
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('conditions this version cannot read do not break it', (
    tester,
  ) async {
    await open(
      tester,
      series: finished(conditions: '{"v":2,"light":"eclipse"}'),
    );
    expect(find.text('10.1 · 2 of 10'), findsOneWidget);
    expect(find.text('Conditions'), findsNothing);
  });

  testWidgets('a series that is not there says so', (tester) async {
    page = Page(tester);
    await page.pump(id: 'gone');
    expect(find.text('This series is no longer here.'), findsOneWidget);
  });

  group('layout', () {
    for (final size in const [
      Size(320, 568),
      Size(390, 844),
      Size(600, 960),
      Size(960, 600),
      Size(1280, 800),
    ]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets('${size.width}x${size.height} at ${scale}x', (
          tester,
        ) async {
          page = Page(tester);
          await page.rifles.save(rifle('r1'));
          await page.series.saveSeries(finished(shots: 12));
          await page.pump(size: size, textScale: scale);
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          // The target is whole on the screen once scrolled to.
          await tester.ensureVisible(find.byType(TargetView));
          await tester.pumpAndSettle();
          final target = tester.getRect(find.byType(TargetView));
          expect(target.width, lessThanOrEqualTo(size.width));
          expect(target.height, lessThanOrEqualTo(size.height));
          expect(target.width, greaterThanOrEqualTo(240));

          await tester.ensureVisible(find.text('Held well'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Delete'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
