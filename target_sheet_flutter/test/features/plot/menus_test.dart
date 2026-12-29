import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/features/plot/conditions/conditions_entry.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  late Plot plot;

  Future<void> open(
    WidgetTester tester, {
    int countingShots = 10,
    int convertibleSighters = 2,
    Rifle? rifleToUse,
    Size size = phone,
    double textScale = 1,
  }) async {
    plot = Plot(tester);
    await plot.start(
      countingShots: countingShots,
      convertibleSighters: convertibleSighters,
      rifle: rifleToUse,
    );
    await plot.pump(size: size, textScale: textScale);
  }

  group('More', () {
    testWidgets('add shot by value stores no position', (tester) async {
      await open(tester);
      await plot.more('Add shot by value');
      await plot.tapText('4');
      expect(plot.last.signalledZone, '4');
      expect(plot.last.xMm, isNull);
    });

    testWidgets('add extra sighter makes the next shot one', (tester) async {
      await open(tester, countingShots: 1, convertibleSighters: 0);
      await plot.tapAt(ModelPoint.zero);
      await plot.more('Add extra sighter');
      expect(find.text('S1'), findsOneWidget);
      await plot.tapAt(const ModelPoint(0, 100));
      expect(plot.last.kind, ShotKind.extraSighter);
      expect(plot.open.shots, hasLength(2));
      // Only the one.
      await plot.tapAt(const ModelPoint(0, 100));
      expect(plot.open.shots, hasLength(2));
      await tester.pump(const Duration(seconds: 5));

      // By value too, and it can be called off.
      await plot.more('Add extra sighter');
      await plot.more('Cancel extra sighter');
      expect(find.byKey(const ValueKey('shot-next')), findsNothing);
      await plot.more('Add extra sighter');
      await plot.more('Add shot by value');
      await plot.tapText('5');
      expect(plot.last.kind, ShotKind.extraSighter);
    });

    testWidgets('go to score skips the sighters', (tester) async {
      await open(tester);
      await plot.more('Go to score');
      expect(plot.open.sightersDone, isTrue);
      await plot.tapAt(ModelPoint.zero);
      expect(plot.last.kind, ShotKind.scoring);
    });

    testWidgets('conversion can be changed, after asking', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      await plot.tapAt(ModelPoint.zero);
      await plot.tapAt(ModelPoint.zero);
      expect(plot.open.conversion, Conversion.none);
      await plot.more('Conversion');
      await plot.tapText('B');
      expect(plot.open.conversion, Conversion.none);
      await plot.tapText('Change');
      expect(plot.open.conversion, Conversion.last);
    });

    testWidgets('conditions has its place', (tester) async {
      await open(tester);
      await plot.tapText('More');
      expect(find.byType(ConditionsEntry), findsOneWidget);
    });

    testWidgets('redo', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      await plot.tapText('Undo');
      await plot.more('Redo');
      expect(plot.open.shots, hasLength(1));
    });

    testWidgets('discard asks first, then leaves', (tester) async {
      await open(tester);
      final id = plot.open.id;
      await plot.more('Discard series');
      await plot.tapText('Keep');
      expect(plot.open.id, id);
      await plot.more('Discard series');
      await plot.tapText('Discard');
      expect(plot.openOrNull, isNull);
      expect((await plot.series.byId(id))!.deletedAt, isNotNull);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('change target asks first when there are shots', (
      tester,
    ) async {
      await open(tester);
      await plot.more('Change target');
      await plot.tapText('ICFRA / NRAA 500y');
      expect(plot.open.faceLabel, 'ICFRA / NRAA 500y');

      await plot.tapAt(ModelPoint.zero);
      await plot.more('Change target');
      await plot.tapText('ICFRA / NRAA 600y');
      await plot.tapText('Cancel');
      expect(plot.open.distanceValue, 500);
      await plot.more('Change target');
      await plot.tapText('ICFRA / NRAA 600y');
      await plot.tapText('Change');
      expect(plot.open.distanceValue, 600);
    });
  });

  testWidgets('a full-height sheet still has a handle to close it', (
    tester,
  ) async {
    await open(tester, size: smallPhone, textScale: 2);
    await plot.tapText('More');
    await tester.fling(
      find.bySemanticsLabel('Dismiss'),
      const Offset(0, 500),
      1000,
    );
    await plot.settle();
    expect(find.text('Add shot by value'), findsNothing);
  });

  group('Series details', () {
    Future<void> enter(WidgetTester tester, String field, String text) async {
      final finder = find.widgetWithText(TextField, field);
      await tester.ensureVisible(finder);
      await tester.enterText(finder, text);
      await tester.pumpAndSettle();
    }

    testWidgets('every field is saved', (tester) async {
      plot = Plot(tester);
      await plot.rifles.save(rifle('Second', clicks: 8, bulletMm: 6.7));
      await plot.ammunition.save(
        Ammunition(
          id: 'a1',
          createdAt: DateTime.utc(2027),
          updatedAt: DateTime.utc(2027),
          name: 'RG 155',
        ),
      );
      await plot.start(rifle: rifle('First'));
      await plot.pump();
      final shotAt = plot.open.shotAt;
      await plot.more('Series details');

      final before = shotAt.toLocal();
      final day = before.day == 15 ? 16 : 15;
      await plot.tap(find.byKey(const ValueKey('date')));
      await plot.tapText('$day');
      await plot.tapText('OK');
      await plot.tapText('OK');
      await enter(tester, 'Title', 'Queen\'s');
      await enter(tester, 'Location', 'Bisley');
      await enter(tester, 'Target number', '42');
      await enter(tester, 'Aperture', '1.2');
      await enter(tester, 'Notes', 'Gusty');
      await plot.tapText('Second');
      await plot.tapText('RG 155');
      await plot.tapText('Electronic');
      await plot.tapText('Change');
      await plot.type('Shots to count', '15');
      await plot.tapText('1');
      await plot.tapText('Save');

      final s = plot.open;
      expect(s.title, 'Queen\'s');
      expect(s.location, 'Bisley');
      expect(s.targetNumber, '42');
      expect(s.aperture, '1.2');
      expect(s.notes, 'Gusty');
      expect(s.rifleId, 'Second');
      expect(s.clicksPerMoa, 8);
      expect(s.gaugeMm, 7.82);
      expect(s.ammunitionId, 'a1');
      expect(s.targetSystem, TargetSystem.electronic);
      expect(s.countingShots, 15);
      expect(s.convertibleSighters, 1);
      // The day chosen, at the same time of day.
      expect(
        s.shotAt.toLocal(),
        DateTime(before.year, before.month, day, before.hour, before.minute),
      );
      expect(s.shotAt.isUtc, isTrue);
    });

    testWidgets('marking is kept if the question is refused', (tester) async {
      await open(tester);
      await plot.more('Series details');
      await plot.tapText('Electronic');
      await plot.tapText('Cancel');
      await plot.tapText('Save');
      expect(plot.open.targetSystem, TargetSystem.handMarked);
    });

    testWidgets('sighters cannot be fewer than were fired', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      await plot.tapAt(ModelPoint.zero);
      await plot.more('Series details');
      final sighters = find.byKey(const ValueKey('sighters'));
      expect(
        find.descendant(of: sighters, matching: find.text('1')),
        findsNothing,
      );
      expect(
        find.descendant(of: sighters, matching: find.text('2')),
        findsOneWidget,
      );
    });
  });

  group('shot menu', () {
    Future<void> menu() => plot.tap(find.byTooltip('Shot menu'));

    testWidgets('nudge moves 0.1 MOA each way', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      final step = plot.face.distance.mmPerMoa * 0.1;
      final at = (plot.last.xMm!, plot.last.yMm!);
      await menu();
      await plot.tap(find.byTooltip('Nudge up'));
      await plot.tap(find.byTooltip('Nudge up'));
      await plot.tap(find.byTooltip('Nudge right'));
      expect(plot.last.xMm, closeTo(at.$1 + step, 1e-6));
      expect(plot.last.yMm, closeTo(at.$2 + 2 * step, 1e-6));
      await plot.tap(find.byTooltip('Nudge down'));
      await plot.tap(find.byTooltip('Nudge left'));
      expect(plot.last.xMm, closeTo(at.$1, 1e-6));
      expect(plot.last.yMm, closeTo(at.$2 + step, 1e-6));
    });

    testWidgets('leave out of group, on and off', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      await menu();
      await plot.tapText('Leave out of group');
      expect(plot.last.excludedFromGroup, isTrue);
      await plot.tapText('Leave out of group');
      expect(plot.last.excludedFromGroup, isFalse);
    });

    testWidgets('use the plotted value clears a signalled one', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      await plot.value('3');
      await menu();
      await plot.tapText('Use the plotted value');
      expect(plot.last.signalledZone, isNull);
      expect(plot.last.computedZone, 'V');
    });

    testWidgets('note', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      await menu();
      await plot.tapText('Note');
      await tester.enterText(find.byType(TextField).last, 'snatched');
      await plot.tapText('Save');
      expect(plot.last.note, 'snatched');
    });

    testWidgets('delete the opened shot, and undo', (tester) async {
      await open(tester);
      await plot.tapAt(ModelPoint.zero);
      await plot.tapAt(const ModelPoint(0, 200));
      final first = plot.open.shots.first;
      await plot.openShot(0);
      await menu();
      await plot.tapText('Delete shot');
      expect(plot.open.shots.single.yMm, closeTo(200, 1e-6));
      // Nothing is left open.
      await plot.tapAt(ModelPoint.zero);
      expect(plot.open.shots, hasLength(2));
      await plot.tapText('Undo');
      await plot.tapText('Undo');
      expect(plot.open.shots.first.id, first.id);
      // The shot that came back is not open.
      await plot.tapAt(const ModelPoint(200, 0));
      expect(plot.open.shots, hasLength(3));
    });
  });
}
