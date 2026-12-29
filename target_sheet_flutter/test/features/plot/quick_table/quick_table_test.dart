import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:targetsheet_core/core.dart';

import '../support.dart';

const _high = ModelPoint(0, 200);
const _right = ModelPoint(200, 0);

void main() {
  late Plot plot;

  Future<void> open(
    WidgetTester tester, {
    int countingShots = 10,
    int convertibleSighters = 2,
    Size size = phone,
    double textScale = 1,
  }) async {
    plot = Plot(tester);
    await plot.start(
      mode: EntryMode.after,
      countingShots: countingShots,
      convertibleSighters: convertibleSighters,
    );
    await plot.pump(size: size, textScale: textScale);
  }

  /// The texts of a row of the table: shot, value, elevation, wind, call.
  List<String> row(WidgetTester tester, Object index) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(
        of: find.byKey(ValueKey('row-$index')),
        matching: find.byType(Text),
      ),
    ))
      text.data!,
  ];

  Future<void> tapRow(Object index) =>
      plot.tap(find.byKey(ValueKey('row-$index')));

  testWidgets('a 2+10 is 12 value taps and the sights, then Finish asks '
      'about conversion', (tester) async {
    await open(tester);
    expect(row(tester, 'next'), ['A', '–', '–', '–', '']);

    await plot.value('V');
    await plot.value('4');
    await plot.type('Elev', '11');
    await plot.type('Wind', '2.5L');
    for (var i = 0; i < 5; i++) {
      await plot.value('5');
    }
    await plot.step('Elev', Icons.add);
    for (var i = 0; i < 5; i++) {
      await plot.value('V');
    }

    final shots = plot.open.shots;
    expect(shots.map((s) => s.signalledZone), [
      'V', '4', '5', '5', '5', '5', '5', 'V', 'V', 'V', 'V', 'V', //
    ]);
    expect(shots.take(2).map((s) => s.kind), everyElement(ShotKind.sighter));
    expect(shots.skip(2).map((s) => s.kind), everyElement(ShotKind.scoring));
    // Blank is not recorded, then each row repeats the one above.
    expect(shots.map((s) => s.elevMoa), [
      null, null, 11, 11, 11, 11, 11, 11.25, 11.25, 11.25, 11.25, 11.25, //
    ]);
    expect(shots.map((s) => s.windMoa), [
      null, null, -2.5, -2.5, -2.5, -2.5, -2.5, //
      -2.5, -2.5, -2.5, -2.5, -2.5,
    ]);
    expect(shots.map((s) => s.xMm), everyElement(isNull));
    expect(row(tester, 0), ['A', 'V', '–', '–', '']);
    expect(row(tester, 2), ['1', '5', '11', '2.5L', '']);
    expect(find.byKey(const ValueKey('row-next')), findsNothing);
    expect(plot.open.conversion, isNull);

    await plot.tapText('Done');
    expect(find.text('Convert:'), findsWidgets);
    expect(find.text('A+B'), findsWidgets);
    expect(find.text('Finish'), findsOneWidget);
  });

  testWidgets('a value on an open row moves to the next row', (tester) async {
    await open(tester);
    await plot.value('5');
    await plot.value('4');
    await plot.value('3');
    await tapRow(0);
    await plot.value('V');
    await plot.value('2');
    expect(plot.open.shots.map((s) => s.signalledZone), ['V', '2', '3']);
    await plot.value('1');
    expect(plot.open.shots.map((s) => s.signalledZone), ['V', '2', '1']);
    // Past the last row is the blank one.
    await plot.value('M');
    expect(plot.open.shots.map((s) => s.signalledZone), ['V', '2', '1', 'M']);
  });

  testWidgets('a touch places the current row, and its value moves on', (
    tester,
  ) async {
    await open(tester);
    await plot.tapAt(_high);
    final placed = plot.last;
    expect(placed.computedZone, isNotNull);
    expect(row(tester, 0)[1], placed.computedZone);

    await plot.value('V');
    expect(plot.open.shots, hasLength(1));
    expect(plot.last.signalledZone, 'V');
    expect(plot.last.xMm, placed.xMm);
    expect(plot.last.computedZone, placed.computedZone);

    await plot.value('4');
    expect(plot.open.shots, hasLength(2));
    expect(plot.last.xMm, isNull);
  });

  testWidgets('positions can follow the values', (tester) async {
    await open(tester);
    await plot.value('5');
    await plot.value('4');
    await tapRow(0);
    await plot.tapAt(_right);
    expect(plot.open.shots, hasLength(2));
    expect(plot.open.shots[0].signalledZone, '5');
    expect(plot.open.shots[0].xMm, closeTo(_right.xMm, 1e-6));
    expect(plot.open.shots[0].computedZone, isNotNull);
    expect(plot.open.shots[1].xMm, isNull);
    // Tapping the row again closes it.
    await tapRow(0);
    await plot.value('3');
    expect(plot.open.shots.map((s) => s.signalledZone), ['5', '4', '3']);
  });

  testWidgets('the sights of an earlier row change that row only', (
    tester,
  ) async {
    await open(tester);
    await plot.type('Elev', '10');
    await plot.value('5');
    await plot.value('5');
    await tapRow(0);
    await plot.step('Elev', Icons.add);
    expect(plot.open.shots.map((s) => s.elevMoa), [10.25, 10]);
    expect(plot.open.currentElevMoa, 10);
  });

  testWidgets('a change on the last row carries to the next', (tester) async {
    await open(tester);
    await plot.tapAt(_high);
    await plot.type('Wind', '1R');
    expect(plot.last.windMoa, 1);
    await plot.value('5');
    await plot.value('5');
    await tapRow(1);
    await plot.type('Elev', '12');
    await tapRow(1);
    await plot.value('4');
    expect(plot.open.shots.map((s) => s.windMoa), [1, 1, 1]);
    expect(plot.open.shots.map((s) => s.elevMoa), [null, 12, 12]);
  });

  testWidgets('the call and the shot menu act on the last shot', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const ValueKey('calls')), findsNothing);
    await plot.value('5');
    await plot.value('4');
    await plot.call('↑');
    expect(plot.open.shots.map((s) => s.call), [null, ShotCall.high]);
    expect(row(tester, 1).last, '↑');
    await plot.call('↑');
    expect(plot.last.call, isNull);

    await plot.tap(find.byTooltip('Shot menu'));
    await plot.tapText('Delete shot');
    expect(plot.open.shots.single.signalledZone, '5');
  });

  testWidgets('a complete series takes no more values', (tester) async {
    await open(tester, countingShots: 1, convertibleSighters: 0);
    await plot.value('5');
    await plot.value('4');
    expect(plot.open.shots.single.signalledZone, '5');
    expect(
      find.text('Series complete. Add an extra sighter or tap Done.'),
      findsOneWidget,
    );
  });

  testWidgets('an armed extra sighter takes the next value', (tester) async {
    await open(tester, countingShots: 1, convertibleSighters: 0);
    // A shot placed by touch and still without a value is not filled instead.
    await plot.tapAt(_high);
    await plot.more('Add extra sighter');
    expect(row(tester, 'next')[0], 'S1');
    await plot.value('5');
    expect(plot.open.shots, hasLength(2));
    expect(plot.last.kind, ShotKind.extraSighter);
    expect(plot.last.signalledZone, '5');
    expect(plot.open.shots.first.signalledZone, isNull);
    // Only the one.
    expect(find.byKey(const ValueKey('row-next')), findsNothing);
  });

  testWidgets('a converted sighter keeps its letter in the list', (
    tester,
  ) async {
    await open(tester);
    await plot.value('V');
    await plot.value('4');
    await plot.tapText('A+B');
    expect(row(tester, 0)[0], '1 (A)');
    expect(row(tester, 1)[0], '2 (B)');
  });

  testWidgets('fits a small phone at 200% text', (tester) async {
    await open(tester, size: smallPhone, textScale: 2);
    await plot.type('Elev', '11.25');
    await plot.type('Wind', '12.5L');
    expect(tester.takeException(), isNull);
    await plot.value('V');
    await plot.call('✕');
    expect(tester.takeException(), isNull);
  });
}
