import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/features/plot/plot_screen.dart';
import 'package:target_sheet/ui/empty_state.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

final start = find.widgetWithText(FilledButton, 'Start');

/// The card of a recent shoot, and its two ways on.
Finder row(String label) => find.byKey(ValueKey('recent-$label'));
Finder again(String label) => find.byKey(ValueKey('again-$label'));

void main() {
  testWidgets('with no series it says so and offers both ways in', (
    tester,
  ) async {
    final app = App(tester);
    await app.returning();
    await app.pump();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Your shoots will appear here.'), findsOneWidget);
    expect(find.text('New series'), findsOneWidget);
    expect(find.text('Enter a past shoot'), findsOneWidget);
    expect(find.text('Resume'), findsNothing);
    expect(find.textContaining('Today:'), findsNothing);
  });

  testWidgets('New series: first time needs a distance, then starts live', (
    tester,
  ) async {
    final app = App(tester);
    await app.returning();
    await app.real(() => app.sights.add(record('s1', elev: 11, wind: -0.5)));
    await app.pump();

    await app.tapText('New series');
    final waiting = find.widgetWithText(FilledButton, 'Choose a distance');
    expect(tester.widget<FilledButton>(waiting).onPressed, isNull);
    expect(find.text('600y\nel 11'), findsOneWidget);
    expect(find.text('300y'), findsOneWidget);
    await app.tapText('600y\nel 11');
    await app.tap(start);

    expect(find.byType(PlotScreen), findsOneWidget);
    final open = (await app.inProgress())!;
    expect(open.faceId, 'icfra-tr-600y@2024');
    expect(open.entryMode, EntryMode.live);
    expect(open.countingShots, 10);
    expect(open.convertibleSighters, 2);
    expect(open.rifleId, 'r1');
    expect(open.currentElevMoa, 11);
    expect(open.currentWindMoa, -0.5);
  });

  testWidgets('every choice on the sheet reaches the series', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.real(
      () => app.ammunition.save(
        Ammunition(id: 'a1', createdAt: t0, updatedAt: t0, name: '155 gr'),
      ),
    );
    await app.pump();

    await app.tapText('New series');
    await app.tapText('DCRA');
    expect(
      find.text(
        'Many Canadian matches use ICFRA targets. Check your programme.',
      ),
      findsOneWidget,
    );
    await app.tapText('m');
    await app.tapText('500m');
    await app.tapText('15');
    await app.tapText('1');
    await app.tapText('None');
    await app.tapText('155 gr');
    await app.tapText('Electronic');
    await app.tap(start);

    final open = (await app.inProgress())!;
    expect(open.faceId, 'dcra-tr-500m@2024');
    expect(open.countingShots, 15);
    expect(open.convertibleSighters, 1);
    expect(open.rifleId, isNull);
    expect(open.ammunitionId, 'a1');
    expect(open.targetSystem, TargetSystem.electronic);
  });

  testWidgets('any other number of shots can be chosen', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.pump();

    await app.tapText('New series');
    await app.tapText('600y');
    await app.tapText('Other');
    await app.tap(find.byIcon(Icons.add));
    await app.tap(start);

    expect((await app.inProgress())!.countingShots, 11);
  });

  testWidgets('NRA UK has no metre faces to choose', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.pump();

    await app.tapText('New series');
    await app.tapText('NRA UK');

    expect(find.text('m'), findsNothing);
    expect(find.text('700y'), findsNothing);
  });

  testWidgets('a repeat shoot takes two taps', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.real(
      () => app.series.saveSeries(
        shoot(
          'old',
          countingShots: 7,
          convertibleSighters: 1,
          system: TargetSystem.electronic,
          zones: ['V', '5', '4'],
        ),
      ),
    );
    await app.real(() => app.sights.add(record('s1', elev: 11)));
    await app.pump();

    const label = 'ICFRA / NRAA 600y';
    expect(find.text('Recent shoots'), findsOneWidget);
    expect(
      find.descendant(of: row(label), matching: find.text('el 11')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row(label), matching: find.text('14.1')),
      findsOneWidget,
    );
    await app.tap(again(label));
    await app.tap(start);

    final open = (await app.inProgress())!;
    expect(open.faceId, 'icfra-tr-600y@2024');
    expect(open.countingShots, 7);
    expect(open.convertibleSighters, 1);
    expect(open.targetSystem, TargetSystem.electronic);
    expect(open.currentElevMoa, 11);
    expect(find.byType(PlotScreen), findsOneWidget);
  });

  testWidgets('the last three distances, newest first', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.real(() async {
      final faces = ['300', '600', '900', '300', '500'];
      for (final (i, d) in faces.indexed) {
        await app.series.saveSeries(
          shoot(
            's$i',
            faceId: 'icfra-tr-${d}y@2024',
            shotAt: t0.subtract(Duration(days: i)),
          ),
        );
      }
    });
    await app.pump();

    final rows = [
      for (final d in [300, 600, 900]) row('ICFRA / NRAA ${d}y'),
    ];
    for (final r in rows) {
      expect(r, findsOneWidget);
    }
    expect(row('ICFRA / NRAA 500y'), findsNothing);
    expect(
      tester.getTopLeft(rows[0]).dy,
      lessThan(tester.getTopLeft(rows[1]).dy),
    );
    expect(
      tester.getTopLeft(rows[1]).dy,
      lessThan(tester.getTopLeft(rows[2]).dy),
    );
  });

  testWidgets('New series is prefilled from last time', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.real(
      () => app.series.saveSeries(
        shoot('old', faceId: 'nrauk-tr-500y@2025', countingShots: 15),
      ),
    );
    await app.pump();

    await app.tapText('New series');
    await app.tap(start);

    final open = (await app.inProgress())!;
    expect(open.faceId, 'nrauk-tr-500y@2025');
    expect(open.countingShots, 15);
  });

  testWidgets('a saved elevation from other ammunition is marked', (
    tester,
  ) async {
    final app = App(tester);
    await app.returning();
    await app.real(() async {
      await app.ammunition.save(
        Ammunition(id: 'a1', createdAt: t0, updatedAt: t0, name: '155 gr'),
      );
      await app.sights.add(record('s1', elev: 12.25, ammunitionId: 'a1'));
    });
    await app.pump();

    await app.tapText('New series');

    expect(find.text('600y\nel 12.25\nfrom 155 gr'), findsOneWidget);
  });

  testWidgets('a past shoot has a date and no sight settings', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.real(() => app.sights.add(record('s1')));
    await app.pump();

    await app.tapText('New series');
    expect(find.byKey(const ValueKey('date')), findsNothing);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await app.settle();

    await app.tapText('Enter a past shoot');
    await app.tap(find.byKey(const ValueKey('date')));
    await app.tapText('OK');
    await app.tapText('OK');
    await app.tapText('600y\nel 12.25');
    await app.tap(start);

    final open = (await app.inProgress())!;
    expect(open.entryMode, EntryMode.after);
    expect(open.currentElevMoa, isNull);
    expect(open.currentWindMoa, isNull);
  });

  testWidgets('the series in progress can be resumed', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.real(
      () => app.series.saveSeries(
        shoot(
          'open',
          status: SeriesStatus.inProgress,
          zones: ['5', 'V', '5', '4'],
        ),
      ),
    );
    await app.pump();

    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('19.1 · 4 of 10'), findsOneWidget);
    await app.tapText('Resume');

    expect(find.byType(PlotScreen), findsOneWidget);
    await app.tap(find.byType(BackButton));
    expect(find.text('Resume'), findsOneWidget);
  });

  group('starting while a series is open asks first:', () {
    Future<App> ask(WidgetTester tester) async {
      final app = App(tester);
      await app.returning();
      await app.real(
        () => app.series.saveSeries(
          shoot('open', status: SeriesStatus.inProgress, zones: ['V']),
        ),
      );
      await app.pump();
      await app.tapText('New series');
      await app.tap(start);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(PlotScreen), findsNothing);
      return app;
    }

    testWidgets('cancel keeps it', (tester) async {
      final app = await ask(tester);
      await app.tapText('Cancel');

      expect((await app.inProgress())!.id, 'open');
      expect(find.byType(PlotScreen), findsNothing);
    });

    testWidgets('finish it', (tester) async {
      final app = await ask(tester);
      await app.tapText('Finish it');

      expect((await app.finished()).single.id, 'open');
      expect((await app.inProgress())!.id, isNot('open'));
      expect(find.byType(PlotScreen), findsOneWidget);
    });

    testWidgets('finish it, with conversion unanswered, opens it instead', (
      tester,
    ) async {
      final app = App(tester);
      await app.returning();
      final open = shoot(
        'open',
        status: SeriesStatus.inProgress,
        zones: ['V', '5'],
      );
      await app.real(
        () => app.series.saveSeries(
          open.copyWith(
            shots: [
              for (final s in open.shots) s.copyWith(kind: ShotKind.sighter),
            ],
          ),
        ),
      );
      await app.pump();
      await app.tapText('New series');
      await app.tap(start);
      await app.tapText('Finish it');

      expect(find.byType(PlotScreen), findsOneWidget);
      expect(await app.finished(), isEmpty);
      final still = (await app.inProgress())!;
      expect(still.id, 'open');
      expect(still.conversion, isNull);
    });

    testWidgets('discard it', (tester) async {
      final app = await ask(tester);
      await app.tapText('Discard it');

      expect(await app.finished(), isEmpty);
      expect((await app.inProgress())!.id, isNot('open'));
      expect(find.byType(PlotScreen), findsOneWidget);
    });
  });

  testWidgets('today counts the series finished today', (tester) async {
    final app = App(tester);
    await app.returning();
    final now = DateTime.now().toUtc();
    await app.real(() async {
      await app.series.saveSeries(shoot('a', shotAt: now, zones: ['V', '5']));
      await app.series.saveSeries(shoot('b', shotAt: now, zones: ['4']));
      await app.series.saveSeries(shoot('c', zones: ['V']));
    });
    await app.pump();

    expect(find.text('Today: 2 series · 14.1'), findsOneWidget);
  });

  testWidgets('a failed save is shown with a retry', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.pump();
    app.series.failWith = StateError('full');
    await app.tapText('New series');
    await app.tapText('600y');
    await app.tap(start);
    await app.tap(find.byType(BackButton));

    expect(find.text('Not saved. Storage may be full.'), findsOneWidget);
    app.series.failWith = null;
    await app.tapText('Try again');
    expect(find.text('Not saved. Storage may be full.'), findsNothing);
  });

  group('lays out', () {
    for (final size in sizes) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('${size.width}x${size.height} at $scale', (tester) async {
          final app = App(tester);
          await app.returning();
          await app.real(() async {
            await app.series.saveSeries(shoot('a', zones: ['V']));
            await app.series.saveSeries(
              shoot('open', status: SeriesStatus.inProgress),
            );
          });
          await app.real(() => app.sights.add(record('s1')));
          await app.pump(size: size, textScale: scale);

          await app.tapText('Enter a past shoot');
          expect(tester.takeException(), isNull);
          // Start stays on screen without scrolling.
          expect(tester.getRect(start).bottom, lessThanOrEqualTo(size.height));
          expect(start.hitTestable(), findsOneWidget);
        });
      }
    }
  });

  testWidgets('targets are big enough and labelled', (tester) async {
    final handle = tester.ensureSemantics();
    final app = App(tester);
    await app.returning();
    await app.real(() => app.series.saveSeries(shoot('a', zones: ['V'])));
    await app.pump();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await app.tapText('New series');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
