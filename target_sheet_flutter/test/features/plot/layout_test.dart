import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/features/plot/quick_table/quick_table.dart';
import 'package:target_sheet/features/plot/wide/wide_layout.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  Future<Plot> open(
    WidgetTester tester, {
    Size size = phone,
    double textScale = 1,
    EntryMode mode = EntryMode.live,
  }) async {
    final plot = Plot(tester);
    await plot.start(mode: mode);
    plot.session.setSight(wind: -2.5, elev: 11);
    for (var i = 0; i < 4; i++) {
      plot.session.logShot(ModelPoint(i * 40.0, 0));
    }
    await plot.pump(size: size, textScale: textScale);
    return plot;
  }

  for (final size in [phone, smallPhone]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('${size.width.toInt()} wide at ${scale}x', (tester) async {
        final plot = await open(tester, size: size, textScale: scale);
        plot.session.setSight(wind: -12.5, elev: 11.25);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Long values leave the buttons their size.
        for (final label in ['Elev', 'Wind']) {
          for (final icon in [Icons.remove, Icons.add]) {
            final button = find.descendant(
              of: plot.stepper(label),
              matching: find.widgetWithIcon(IconButton, icon),
            );
            expect(tester.getSize(button).width, greaterThanOrEqualTo(56));
            expect(tester.getSize(button).height, greaterThanOrEqualTo(56));
            expect(tester.getRect(button).right, lessThanOrEqualTo(size.width));
          }
        }
        final box = tester.getRect(find.byKey(target));
        expect(box.width, box.height);
        expect(box.width, greaterThanOrEqualTo(280));

        // The bottom bar is on screen and big enough to hit.
        final screen = Offset.zero & size;
        for (final label in ['Undo', 'Graphs', 'More', 'Done']) {
          final button = find.ancestor(
            of: find.text(label),
            matching: find.bySubtype<ButtonStyleButton>(),
          );
          final rect = tester.getRect(button);
          expect(rect.height, greaterThanOrEqualTo(56), reason: label);
          expect(rect.width, greaterThanOrEqualTo(48), reason: label);
          expect(screen.contains(rect.topLeft), isTrue, reason: label);
          expect(rect.bottom, lessThanOrEqualTo(size.height), reason: label);
          expect(rect.right, lessThanOrEqualTo(size.width), reason: label);
        }

        // The lower part scrolls to every control.
        for (final finder in [
          find.bySemanticsLabel('Increase Elev'),
          find.bySemanticsLabel('Increase Wind'),
          find.byTooltip('Shot menu'),
          find.text('Apply'),
          find.text('Convert:'),
        ]) {
          if (finder.evaluate().isEmpty) continue;
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          expect(finder.hitTestable(), findsWidgets);
        }
        expect(tester.takeException(), isNull);

        for (final open in ['More', 'Done']) {
          await plot.tapText(open);
          expect(tester.takeException(), isNull, reason: open);
          await plot.dismiss();
        }
        await plot.tap(find.byTooltip('Shot menu'));
        expect(tester.takeException(), isNull);
        await plot.dismiss();
        await plot.more('Series details');
        expect(tester.takeException(), isNull);
        await plot.tap(find.byTooltip('Close'));
        await plot.tapText('Graphs');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('only landscape uses the wide layout', (tester) async {
    await open(tester, size: const Size(844, 390));
    expect(find.byType(WideLayout), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(1180, 820);
    await tester.pumpAndSettle();
    expect(find.byType(WideLayout), findsOneWidget);
    tester.view.physicalSize = const Size(820, 1180);
    await tester.pumpAndSettle();
    expect(find.byType(WideLayout), findsNothing);
    tester.view.physicalSize = phone;
    await tester.pumpAndSettle();
    expect(find.byType(WideLayout), findsNothing);
  });

  testWidgets('a past shoot opens the lower part as the quick table', (
    tester,
  ) async {
    await open(tester, mode: EntryMode.after);
    expect(find.byType(QuickTable), findsOneWidget);
  });
}
