import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/features/plot/shot_strip.dart';
import 'package:target_sheet/features/plot/wide/wide_layout.dart';
import 'package:target_sheet/rendering/graphs/shot_graph.dart';
import 'package:targetsheet_core/core.dart';

import '../support.dart';

const landscapePhone = Size(844, 390);
const tablet = Size(820, 1180);
const wideTablet = Size(1180, 820);
const smallWideTablet = Size(960, 600);
const uprightTablets = [tablet, Size(600, 960), Size(800, 1280)];

Finder graph(GraphAxis axis) =>
    find.byWidgetPredicate((w) => w is ShotGraph && w.axis == axis);

void main() {
  Future<Plot> open(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    bool leftHanded = false,
  }) async {
    final plot = Plot(tester);
    await plot.set(AppSettings(leftHanded: leftHanded));
    await plot.start();
    plot.session.setSight(wind: -2.5, elev: 11);
    for (var i = 0; i < 4; i++) {
      plot.session.logShot(ModelPoint(i * 40.0, 0));
    }
    await plot.pump(size: size, textScale: textScale);
    return plot;
  }

  /// The graphs share the target's scale: level with it and under it.
  void expectAligned(WidgetTester tester, {required bool windUnder}) {
    final box = tester.getRect(find.byKey(target));
    final elevation = tester.getRect(graph(GraphAxis.elevation));
    final wind = tester.getRect(graph(GraphAxis.wind));
    expect(box.width, closeTo(box.height, 0.01));
    expect(elevation.top, closeTo(box.top, 0.01));
    expect(elevation.height, closeTo(box.height, 0.01));
    expect(wind.width, closeTo(box.width, 0.01));
    if (windUnder) {
      expect(wind.left, closeTo(box.left, 0.01));
      expect(wind.top, closeTo(box.bottom, 0.01));
      expect(elevation.left, closeTo(box.right, 0.01));
    }
  }

  Future<void> expectControlsReachable(WidgetTester tester) async {
    for (final finder in [
      find.bySemanticsLabel('Increase Elev'),
      find.bySemanticsLabel('Increase Wind'),
      find.byTooltip('Shot menu'),
    ]) {
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      expect(finder.hitTestable(), findsWidgets);
    }
  }

  for (final scale in [1.0, 2.0]) {
    for (final size in uprightTablets) {
      testWidgets('$size upright at ${scale}x', (tester) async {
        await open(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        // Beside a column of controls the target would be tiny, so it is on top.
        expect(find.byType(WideLayout), findsNothing);
        final box = tester.getRect(find.byKey(target));
        expect(box.width, greaterThanOrEqualTo(400));
        expect(box.width, closeTo(box.height, 0.01));
        await expectControlsReachable(tester);
        expect(find.byKey(const ValueKey('row-3')), findsOneWidget);
        expect(find.text('Graphs'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    for (final size in [wideTablet, smallWideTablet]) {
      testWidgets('$size at ${scale}x', (tester) async {
        await open(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        expectAligned(tester, windUnder: true);

        final screen = Offset.zero & size;
        for (final finder in [
          find.byKey(target),
          graph(GraphAxis.elevation),
          graph(GraphAxis.wind),
          find.byType(ShotStrip),
        ]) {
          final rect = tester.getRect(finder);
          expect(screen.expandToInclude(rect), screen);
        }
        final left = tester.getRect(graph(GraphAxis.elevation)).right;
        expect(
          tester.getRect(find.byType(ShotStrip)).left,
          greaterThanOrEqualTo(left),
        );

        await expectControlsReachable(tester);
        // Both graphs are always up, so there is nothing to ask for.
        expect(find.text('Graphs'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('phone in landscape at ${scale}x', (tester) async {
      final plot = await open(tester, size: landscapePhone, textScale: scale);
      expect(tester.takeException(), isNull);
      final box = tester.getRect(find.byKey(target));
      expect(box.width, closeTo(box.height, 0.01));
      expect(graph(GraphAxis.elevation), findsNothing);
      expect(graph(GraphAxis.wind), findsNothing);
      await expectControlsReachable(tester);

      await plot.tapText('Graphs');
      expect(tester.takeException(), isNull);
      expect(tester.getRect(find.byKey(target)), box);
      expectAligned(tester, windUnder: false);
      expect(find.bySemanticsLabel('Increase Elev'), findsNothing);
      await tester.ensureVisible(graph(GraphAxis.wind));
      await tester.ensureVisible(find.byType(ShotStrip));
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone in landscape with the keyboard up at ${scale}x', (
      tester,
    ) async {
      await open(tester, size: landscapePhone, textScale: scale);
      tester.view.viewInsets = const FakeViewPadding(bottom: 230);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  // Less the status and navigation bars.
  for (final size in [const Size(600, 912), const Size(800, 1232)]) {
    testWidgets('$size needs no scrolling to log or adjust', (tester) async {
      await open(tester, size: size);
      for (final finder in [
        find.descendant(
          of: find.byKey(const ValueKey('values')),
          matching: find.text('5'),
        ),
        find.bySemanticsLabel('Increase Elev'),
        find.bySemanticsLabel('Increase Wind'),
      ]) {
        expect(finder.hitTestable(), findsWidgets);
      }
      expect(
        tester.getRect(find.byKey(target)).width,
        greaterThanOrEqualTo(360),
      );
    });
  }

  for (final size in [smallWideTablet, const Size(600, 960)]) {
    testWidgets('$size with any height of keyboard up', (tester) async {
      await open(tester, size: size);
      for (var inset = 0.0; inset <= 400; inset += 2) {
        tester.view.viewInsets = FakeViewPadding(bottom: inset);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'keyboard $inset high');
      }
    });
  }

  for (final size in [landscapePhone, wideTablet]) {
    testWidgets('right-handed has the target on the left at $size', (
      tester,
    ) async {
      await open(tester, size: size);
      expect(
        tester.getRect(find.byKey(target)).right,
        lessThanOrEqualTo(tester.getRect(find.byType(ShotStrip)).left),
      );
    });

    testWidgets('left-handed puts the target on the right at $size', (
      tester,
    ) async {
      await open(tester, size: size, leftHanded: true);
      expect(find.byType(WideLayout), findsOneWidget);
      expect(
        tester.getRect(find.byKey(target)).left,
        greaterThanOrEqualTo(tester.getRect(find.byType(ShotStrip)).right),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final size in [tablet, wideTablet, const Size(700, 500)]) {
    testWidgets('the full shot table is with the controls at $size', (
      tester,
    ) async {
      final plot = await open(tester, size: size);
      final rows = find.byKey(const ValueKey('row-0'));
      expect(find.text('Call'), findsWidgets);
      expect(find.byKey(const ValueKey('row-3')), findsOneWidget);
      await plot.tap(rows);
      expect(find.text('Shot A was fired on'), findsOneWidget);
      // Again closes it, as does the next row.
      await plot.tap(rows);
      expect(find.text('Shot A was fired on'), findsNothing);
      await plot.tap(rows);
      await plot.tap(find.byKey(const ValueKey('row-next')));
      expect(find.text('Shot A was fired on'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a phone has no shot table, in either direction', (tester) async {
    await open(tester, size: landscapePhone);
    expect(find.byKey(const ValueKey('row-0')), findsNothing);
    expect(find.text('Graphs'), findsOneWidget);
    tester.view.physicalSize = phone;
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('row-0')), findsNothing);
    expect(find.text('Graphs'), findsOneWidget);
  });

  testWidgets('a past shoot has one table on a tablet', (tester) async {
    final plot = Plot(tester);
    await plot.start(mode: EntryMode.after);
    plot.session.logValue('5');
    await plot.pump(size: wideTablet);
    expect(find.byKey(const ValueKey('row-0')), findsOneWidget);
  });

  testWidgets('rotating mid-placement loses nothing', (tester) async {
    final plot = await open(tester, size: phone);
    final gesture = await tester.startGesture(plot.at(const ModelPoint(0, 0)));
    await tester.pump();

    for (final size in [landscapePhone, wideTablet, tablet]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    const to = ModelPoint(100, 50);
    await gesture.moveTo(plot.at(to));
    await gesture.up();
    await plot.settle();

    expect(plot.open.shots, hasLength(5));
    expect(plot.last.xMm, closeTo(to.xMm, 0.001));
    expect(plot.last.yMm, closeTo(to.yMm, 0.001));
  });
}
