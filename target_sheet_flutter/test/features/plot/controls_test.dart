import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/rendering/graphs/shot_graph.dart';
import 'package:target_sheet/state/session.dart';
import 'package:target_sheet/ui/status_banner.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  late Plot plot;

  Future<void> open(
    WidgetTester tester, {
    EntryMode mode = EntryMode.live,
    AppSettings? settings,
    Rifle? rifleToUse,
    int convertibleSighters = 2,
  }) async {
    plot = Plot(tester);
    if (settings != null) await plot.set(settings);
    await plot.start(
      mode: mode,
      rifle: rifleToUse,
      convertibleSighters: convertibleSighters,
    );
    await plot.pump();
  }

  testWidgets('header and strip show the score and labels', (tester) async {
    await open(tester);
    expect(find.text('ICFRA / NRAA 600y'), findsOneWidget);
    expect(find.text('0.0 · 0 of 10'), findsOneWidget);
    plot.session.logValue('4');
    plot.session.logValue('5');
    plot.session.logValue('V');
    await tester.pumpAndSettle();
    expect(find.text('5.1 · 1 of 10'), findsOneWidget);
    for (final text in ['A4', 'B5', '1V']) {
      expect(find.text(text), findsOneWidget);
    }
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('shot-next')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a signalled value that differs from the plot is marked', (
    tester,
  ) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);
    expect(find.byKey(const ValueKey('differs')), findsNothing);
    await plot.value('4');
    expect(plot.last.signalledZone, '4');
    expect(find.byKey(const ValueKey('differs')), findsOneWidget);
  });

  testWidgets('value and call rows act on the last or the opened shot', (
    tester,
  ) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);
    await plot.tapAt(ModelPoint.zero);
    await plot.value('3');
    expect(plot.last.signalledZone, '3');
    expect(plot.open.shots.first.signalledZone, isNull);

    await plot.call('↑');
    expect(plot.last.call, ShotCall.high);
    expect(plot.last.excludedFromGroup, isTrue);
    await plot.call('↑');
    expect(plot.last.call, isNull);
    expect(plot.last.excludedFromGroup, isFalse);

    await plot.openShot(0);
    await plot.value('M');
    await plot.call('✓');
    expect(plot.open.shots.first.signalledZone, 'M');
    expect(plot.open.shots.first.call, ShotCall.good);
    expect(plot.last.signalledZone, '3');
  });

  testWidgets('the sight row steps by a click and takes typing', (
    tester,
  ) async {
    await open(tester);
    expect(plot.stepperText('Elev'), isNull);
    expect(plot.stepperText('Wind'), isNull);
    await plot.step('Elev', Icons.add);
    expect(plot.open.currentElevMoa, 0.25);
    await plot.step('Wind', Icons.remove);
    expect(plot.open.currentWindMoa, -0.25);
    expect(plot.stepperText('Wind'), '0.25L');
    await plot.type('Elev', '11');
    await plot.type('Wind', '2.5l');
    expect(plot.open.currentElevMoa, 11);
    expect(plot.open.currentWindMoa, -2.5);
    await plot.type('Wind', 'R 1');
    expect(plot.open.currentWindMoa, 1);
    await plot.type('Wind', '0');
    expect(plot.open.currentWindMoa, 0);
  });

  // A stylus started handwriting instead of the keyboard, and the letter
  // keyboard asked for wind refused a number without L or R.
  testWidgets('typed sights ask for a number pad, stylus or not', (
    tester,
  ) async {
    await open(tester);
    for (final label in ['Elev', 'Wind']) {
      await plot.tap(
        find
            .descendant(of: plot.stepper(label), matching: find.byType(InkWell))
            .at(1),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.stylusHandwritingEnabled, isFalse);
      expect(
        field.keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('cancelling typed wind changes nothing', (tester) async {
    await open(tester);
    await plot.type('Wind', '2L');
    await plot.tap(
      find
          .descendant(of: plot.stepper('Wind'), matching: find.byType(InkWell))
          .at(1),
    );
    await tester.enterText(find.byType(TextField), '9');
    await plot.tapText('Cancel');
    expect(plot.open.currentWindMoa, -2);
  });

  testWidgets('the sight row shows the opened shot, and changes only it', (
    tester,
  ) async {
    await open(tester);
    await plot.type('Elev', '11');
    await plot.tapAt(ModelPoint.zero);
    await plot.type('Elev', '12');
    await plot.openShot(0);
    expect(find.text('Shot A was fired on'), findsOneWidget);
    expect(plot.stepperText('Elev'), '11');
    await plot.step('Elev', Icons.add);
    await plot.step('Wind', Icons.add);
    expect(plot.last.elevMoa, 11.25);
    expect(plot.last.windMoa, 0.25);
    expect(plot.open.currentElevMoa, 12);
  });

  /// Two shots a MOA low and left of centre on elevation 11, wind 0.
  Future<void> twoShots(WidgetTester tester) async {
    plot.session.setSight(wind: 0, elev: 11);
    final moa = plot.face.distance.mmPerMoa;
    plot.session.logShot(ModelPoint(-moa, -moa));
    plot.session.logShot(ModelPoint(-moa, -moa));
    await tester.pumpAndSettle();
  }

  testWidgets('the suggestion shows from two shots and applies', (
    tester,
  ) async {
    await open(tester);
    plot.session.setSight(wind: 0, elev: 11);
    plot.session.logShot(const ModelPoint(0, 0));
    await tester.pumpAndSettle();
    expect(find.textContaining('Suggested'), findsNothing);
    plot.session.undo();
    await twoShots(tester);
    expect(find.text('Suggested el 12 (2)'), findsOneWidget);
    await plot.tapText('Suggested el 12 (2)');
    expect(find.text('Suggested el 12 (2) · mean el 12.00'), findsOneWidget);
    await plot.tapText('Apply');
    expect(plot.open.currentElevMoa, 12);
    expect(plot.open.currentWindMoa, 0);
  });

  testWidgets('wind is suggested only when switched on', (tester) async {
    await open(tester, settings: const AppSettings(suggestWind: true));
    await twoShots(tester);
    expect(find.text('Suggested el 12 wind 1R (2)'), findsOneWidget);
    await plot.tapText('Apply');
    expect(plot.open.currentWindMoa, 1);
  });

  for (final (name, mode, settings) in [
    ('quiet mode', EntryMode.live, const AppSettings(quietMode: true)),
    ('a past shoot', EntryMode.after, null),
    (
      'both switched off',
      EntryMode.live,
      const AppSettings(suggestElevation: false),
    ),
  ]) {
    testWidgets('no suggestion in $name', (tester) async {
      await open(tester, mode: mode, settings: settings);
      await twoShots(tester);
      expect(find.textContaining('Suggested'), findsNothing);
    });
  }

  testWidgets('the conversion line appears after the last sighter', (
    tester,
  ) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);
    expect(find.text('Convert:'), findsNothing);
    await plot.tapAt(ModelPoint.zero);
    expect(find.text('Convert:'), findsOneWidget);
    await plot.tapText('A+B');
    expect(plot.open.conversion, Conversion.both);
    expect(find.text('Convert:'), findsNothing);
  });

  testWidgets('one sighter offers None and A; live, it goes on scoring', (
    tester,
  ) async {
    await open(tester, convertibleSighters: 1);
    await plot.tapAt(ModelPoint.zero);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('A+B'), findsNothing);
    await plot.tapAt(ModelPoint.zero);
    expect(plot.open.conversion, Conversion.none);
    expect(find.text('Convert:'), findsNothing);
  });

  testWidgets('undo, and graphs in place of the controls', (tester) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);
    await plot.tapText('Undo');
    expect(plot.open.shots, isEmpty);

    await plot.tapText('Graphs');
    expect(find.byType(ShotGraph), findsNWidgets(2));
    expect(plot.stepper('Elev'), findsNothing);
    final box = tester.getRect(find.byKey(target));
    Rect graph(GraphAxis axis) => tester.getRect(
      find.byWidgetPredicate((w) => w is ShotGraph && w.axis == axis),
    );
    expect(graph(GraphAxis.wind).left, box.left);
    expect(graph(GraphAxis.wind).width, box.width);
    expect(graph(GraphAxis.elevation).height, box.height);
    await plot.tapText('Graphs');
    expect(plot.stepper('Elev'), findsOneWidget);
  });

  testWidgets('a failed save shows the banner until it is retried', (
    tester,
  ) async {
    await open(tester);
    plot.series.failWith = Exception('full');
    await plot.tapAt(ModelPoint.zero);
    expect(find.text('Not saved. Storage may be full.'), findsOneWidget);
    plot.series.failWith = null;
    await plot.tapText('Try again');
    expect(find.byType(StatusBanner), findsNothing);
    expect((await plot.series.byId(plot.open.id))!.shots, hasLength(1));
  });

  testWidgets('an unknown target says so and keeps the scores', (tester) async {
    plot = Plot(tester);
    await plot.start();
    plot.session.logValue('5');
    // Let the queued save land first, or it overwrites the change.
    await plot.flush();
    final series = plot.open.copyWith(faceId: 'gone', faceLabel: 'Old 600');
    await plot.series.saveSeries(series);
    await plot.real(() async {
      plot.container.invalidate(seriesSessionProvider);
      await plot.container.read(seriesSessionProvider.future);
    });
    await plot.pump();
    expect(
      find.text(
        'This series uses a target this version does not know. '
        'Scores are kept.',
      ),
      findsOneWidget,
    );
    expect(find.text('5.0 · 0 of 10'), findsNothing);
    expect(find.text('A5'), findsOneWidget);
  });
}
