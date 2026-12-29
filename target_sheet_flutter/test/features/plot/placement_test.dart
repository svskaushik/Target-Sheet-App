import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/rendering/target/target_view.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

const _high = ModelPoint(0, 200);
const _right = ModelPoint(200, 0);

void main() {
  late Plot plot;

  Future<void> open(
    WidgetTester tester, {
    int countingShots = 10,
    int convertibleSighters = 2,
  }) async {
    plot = Plot(tester);
    await plot.start(
      countingShots: countingShots,
      convertibleSighters: convertibleSighters,
    );
    await plot.pump();
  }

  void expectAt(Shot shot, ModelPoint p) {
    expect(shot.xMm, closeTo(p.xMm, 1e-6));
    expect(shot.yMm, closeTo(p.yMm, 1e-6));
  }

  double zoom(WidgetTester tester) {
    final view = tester.widget<TargetView>(find.byType(TargetView));
    return view.transform.pxPerMm;
  }

  testWidgets('the shot is placed on lift, where the finger ended', (
    tester,
  ) async {
    await open(tester);
    final finger = await tester.startGesture(plot.at(ModelPoint.zero));
    await tester.pump();
    expect(find.byType(TargetMagnifier), findsOneWidget);
    await finger.moveTo(plot.at(_high));
    await tester.pump();
    expect(plot.open.shots, isEmpty);
    expect(plot.vibrations, 0);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.byType(TargetMagnifier), findsNothing);
    expectAt(plot.last, _high);
    expect(plot.vibrations, 1);
  });

  testWidgets('the live zone follows the finger', (tester) async {
    await open(tester);
    final finger = await tester.startGesture(plot.at(ModelPoint.zero));
    await tester.pump();
    expect(find.byKey(const ValueKey('live-zone')), findsOneWidget);
    String zone() =>
        tester.widget<Text>(find.byKey(const ValueKey('live-zone'))).data!;
    expect(zone(), 'V');
    await finger.moveTo(plot.at(const ModelPoint(0, 280)));
    await tester.pump();
    expect(zone(), '4');
    await finger.up();
  });

  testWidgets('the magnifier is in the top corner away from the finger', (
    tester,
  ) async {
    await open(tester);
    final box = tester.getRect(find.byKey(target));
    var finger = await tester.startGesture(plot.at(const ModelPoint(-200, 0)));
    await tester.pump();
    expect(tester.getRect(find.byType(TargetMagnifier)).topRight, box.topRight);
    await finger.cancel();
    finger = await tester.startGesture(plot.at(_right));
    await tester.pump();
    expect(tester.getRect(find.byType(TargetMagnifier)).topLeft, box.topLeft);
    await finger.cancel();
    await tester.pump();
    expect(plot.open.shots, isEmpty);
  });

  testWidgets('a quick tap places at that point; no vibration if off', (
    tester,
  ) async {
    plot = Plot(tester);
    await plot.set(const AppSettings(haptics: false));
    await plot.start();
    await plot.pump();
    await plot.tapAt(_right);
    expectAt(plot.last, _right);
    expect(plot.vibrations, 0);
  });

  testWidgets('a second finger cancels the placement and zooms', (
    tester,
  ) async {
    await open(tester);
    final before = zoom(tester);
    final centre = tester.getCenter(find.byKey(target));
    final one = await tester.startGesture(centre - const Offset(30, 0));
    final two = await tester.startGesture(centre + const Offset(30, 0));
    await tester.pump();
    expect(find.byType(TargetMagnifier), findsNothing);
    await one.moveTo(centre - const Offset(90, 0));
    await two.moveTo(centre + const Offset(90, 0));
    await tester.pump();
    expect(zoom(tester), closeTo(before * 3, 1e-6));
    // The finger left behind places nothing.
    await two.up();
    await one.moveTo(centre);
    await one.up();
    await tester.pumpAndSettle();
    expect(plot.open.shots, isEmpty);

    // Zoom stops at 8 times.
    final a = await tester.startGesture(centre - const Offset(5, 0));
    final b = await tester.startGesture(centre + const Offset(5, 0));
    await a.moveTo(centre - const Offset(150, 0));
    await b.moveTo(centre + const Offset(150, 0));
    await tester.pump();
    expect(zoom(tester), closeTo(before * 8, 1e-6));
    await a.up();
    await b.up();

    await plot.tap(find.byTooltip('Fit target'));
    expect(zoom(tester), closeTo(before, 1e-9));
  });

  testWidgets('a tap when zoomed lands on the zoomed spot', (tester) async {
    await open(tester);
    final box = tester.getRect(find.byKey(target));
    final centre = box.center;
    final a = await tester.startGesture(centre - const Offset(30, 0));
    final b = await tester.startGesture(centre + const Offset(30, 0));
    await a.moveTo(centre - const Offset(60, 0));
    await b.moveTo(centre + const Offset(60, 0));
    await a.up();
    await b.up();
    await tester.pump();
    final view = tester.widget<TargetView>(find.byType(TargetView)).transform;
    final spot = centre + const Offset(40, -40);
    await tester.tapAt(spot);
    await tester.pumpAndSettle();
    expectAt(plot.last, view.fromCanvas(spot - box.topLeft));
  });

  testWidgets('finger placements are ignored for 500 ms after a stylus', (
    tester,
  ) async {
    await open(tester);
    final pen = await tester.startGesture(
      plot.at(_high),
      kind: PointerDeviceKind.stylus,
    );
    // A resting hand while the pen is down.
    await tester.tapAt(plot.at(_right));
    await pen.up();
    await tester.pump();
    expect(plot.open.shots, hasLength(1));
    expectAt(plot.last, _high);

    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(plot.at(_right));
    await tester.pump();
    expect(plot.open.shots, hasLength(1));

    await tester.pump(const Duration(milliseconds: 500));
    await plot.tapAt(_right);
    expect(plot.open.shots, hasLength(2));
  });

  testWidgets('a stylus takes over from a finger already down', (tester) async {
    await open(tester);
    final palm = await tester.startGesture(plot.at(_right));
    final pen = await tester.startGesture(
      plot.at(_high),
      kind: PointerDeviceKind.stylus,
    );
    await pen.up();
    await palm.up();
    await tester.pumpAndSettle();
    expect(plot.open.shots, hasLength(1));
    expectAt(plot.last, _high);
  });

  testWidgets('five taps on one spot give five shots and move none', (
    tester,
  ) async {
    await open(tester);
    for (var i = 0; i < 5; i++) {
      await plot.tapAt(_high);
    }
    expect(plot.open.shots, hasLength(5));
    for (final shot in plot.open.shots) {
      expectAt(shot, _high);
    }
  });

  testWidgets('only an open shot can be dragged', (tester) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);

    // Not open: a drag that starts on it logs a new shot.
    await tester.dragFrom(plot.at(ModelPoint.zero), const Offset(60, 0));
    await tester.pumpAndSettle();
    expect(plot.open.shots, hasLength(2));
    expectAt(plot.open.shots.first, ModelPoint.zero);

    await plot.openShot(0);
    final finger = await tester.startGesture(
      plot.at(ModelPoint.zero) + const Offset(0, 20),
    );
    await finger.moveTo(plot.at(_high) + const Offset(0, 20));
    await finger.up();
    await tester.pumpAndSettle();
    expect(plot.open.shots, hasLength(2));
    expectAt(plot.open.shots.first, _high);

    // A tap on the open shot leaves it where it is.
    final moved = plot.open.shots.first;
    await tester.tapAt(plot.at(_high) + const Offset(10, 0));
    await tester.pumpAndSettle();
    expect(plot.open.shots.first, moved);
  });

  testWidgets('a wobbly tap on the open shot does not move it', (tester) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);
    await plot.openShot(0);
    final shot = plot.last;
    final finger = await tester.startGesture(plot.at(ModelPoint.zero));
    await finger.moveBy(const Offset(2, 0));
    await finger.up();
    await tester.pumpAndSettle();
    expect(plot.last, shot);
  });

  testWidgets(
    'an iOS back swipe from the left edge changes nothing',
    (tester) async {
      await open(tester);
      final y = tester.getCenter(find.byKey(target)).dy;
      await tester.dragFrom(Offset(10, y), const Offset(100, 0));
      await plot.settle();
      expect(plot.openOrNull?.shots, isEmpty);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('the left edge takes shots elsewhere than iOS', (tester) async {
    await open(tester);
    final y = tester.getCenter(find.byKey(target)).dy;
    await tester.tapAt(Offset(10, y));
    await plot.settle();
    expect(plot.open.shots, hasLength(1));
  });

  testWidgets('a second finger on the Fit button cancels the placement', (
    tester,
  ) async {
    await open(tester);
    final one = await tester.startGesture(plot.at(ModelPoint.zero));
    final two = await tester.startGesture(
      tester.getCenter(find.byTooltip('Fit target')),
    );
    await one.up();
    await two.up();
    await plot.settle();
    expect(plot.open.shots, isEmpty);

    // And the other way round.
    final button = await tester.startGesture(
      tester.getCenter(find.byTooltip('Fit target')),
    );
    final finger = await tester.startGesture(plot.at(ModelPoint.zero));
    await finger.up();
    await button.up();
    await plot.settle();
    expect(plot.open.shots, isEmpty);
  });

  testWidgets('a touch away from the open shot says how to carry on', (
    tester,
  ) async {
    await open(tester);
    await plot.tapAt(ModelPoint.zero);
    await plot.tapAt(_high);
    await plot.openShot(1);
    await plot.tapAt(_right);
    expect(
      find.text('Editing shot B. Tap the next shot to carry on.'),
      findsOneWidget,
    );
    expect(plot.open.shots, hasLength(2));
    expectAt(plot.last, _high);
    await tester.pump(const Duration(seconds: 5));

    // Tapping the outlined next shot closes it.
    await plot.tap(find.byKey(const ValueKey('shot-next')));
    await plot.tapAt(_right);
    expect(plot.open.shots, hasLength(3));

    // So does tapping it again.
    await plot.openShot(0);
    await plot.openShot(0);
    await plot.tapAt(_right);
    expect(plot.open.shots, hasLength(4));
  });

  testWidgets('an open shot with no position takes the touch', (tester) async {
    await open(tester);
    plot.session.logValue('4');
    await tester.pumpAndSettle();
    await plot.openShot(0);
    await plot.tapAt(_high);
    expect(plot.open.shots, hasLength(1));
    expectAt(plot.last, _high);
    expect(plot.last.signalledZone, '4');
  });

  testWidgets('a complete series takes no more', (tester) async {
    await open(tester, countingShots: 1, convertibleSighters: 0);
    await plot.tapAt(_high);
    await plot.tapAt(_right);
    expect(plot.open.shots, hasLength(1));
    expect(
      find.text('Series complete. Add an extra sighter or tap Done.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('shot-next')), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a full 2+10 is logged and finished with taps only', (
    tester,
  ) async {
    await open(tester);
    for (var i = 0; i < 12; i++) {
      await plot.tapAt(ModelPoint(i * 10 - 60, 0));
    }
    expect(nextShotKind(plot.open), isNull);
    expect(totalOf(plot.open).fired, 10);
    final id = plot.open.id;
    await plot.tapText('Done');
    await plot.tapText('Finish');
    expect((await plot.series.byId(id))!.status, SeriesStatus.finished);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('resizing keeps the half-placed shot and the zoom', (
    tester,
  ) async {
    await open(tester);
    final finger = await tester.startGesture(plot.at(_high));
    await tester.pump();
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.byType(TargetMagnifier), findsOneWidget);
    await finger.up();
    await tester.pumpAndSettle();
    expectAt(plot.last, _high);
  });
}
