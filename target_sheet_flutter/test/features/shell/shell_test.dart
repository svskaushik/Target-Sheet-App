import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/features/book/detail/series_page.dart';
import 'package:target_sheet/features/book/list/book_screen.dart';
import 'package:target_sheet/features/plot/plot_screen.dart';
import 'package:target_sheet/features/rifles/rifles_screen.dart';
import 'package:target_sheet/features/settings/settings_screen.dart';
import 'package:target_sheet/features/shoot/series_sheet.dart';
import 'package:target_sheet/state/session.dart';
import 'package:targetsheet_core/core.dart';

import '../shoot/support.dart';

/// The sizes this card is checked at.
const shellSizes = [
  Size(320, 568),
  Size(390, 844),
  Size(600, 960),
  Size(960, 600),
  Size(1280, 800),
];

const tablet = Size(1280, 800);
const label = 'ICFRA / NRAA 600y';

final bar = find.byType(NavigationBar);
final rail = find.byType(NavigationRail);
final gear = find.byTooltip('Settings').hitTestable();

/// The row of series [id] in the Book.
Finder bookRow(String id) => find.byKey(ValueKey('series-$id'));

Future<void> tab(App app, String name) => app.tap(
  find.descendant(
    of: find.byWidgetPredicate(
      (w) => w is NavigationBar || w is NavigationRail,
    ),
    matching: find.text(name),
  ),
);

Future<void> back(App app) => app.tap(find.byType(BackButton).hitTestable());

Future<App> twoShoots(
  WidgetTester tester, {
  Size size = phone,
  double textScale = 1,
}) async {
  final app = App(tester);
  await app.returning();
  await app.real(() async {
    await app.series.saveSeries(shoot('a', zones: ['V', '5', '4']));
    await app.series.saveSeries(
      shoot('b', shotAt: t0.subtract(const Duration(days: 1)), zones: ['3']),
    );
  });
  await app.pump(size: size, textScale: textScale);
  return app;
}

void main() {
  testWidgets('Android Back returns to Shoot before leaving the app', (
    tester,
  ) async {
    final app = await twoShoots(tester);
    await tab(app, 'Book');
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(bar).selectedIndex, 0);
  });

  for (final size in shellSizes) {
    final wide = size.width >= 840;
    testWidgets('${size.width}: ${wide ? 'side rail' : 'bottom tabs'}', (
      tester,
    ) async {
      final app = App(tester);
      await app.returning();
      await app.pump(size: size);

      expect(wide ? rail : bar, findsOneWidget);
      expect(wide ? bar : rail, findsNothing);
    });
  }

  testWidgets('there are no tabs during the first run', (tester) async {
    await App(tester).pump();

    expect(bar, findsNothing);
    expect(rail, findsNothing);
  });

  for (final size in [phone, tablet]) {
    testWidgets('${size.width}: three tabs, each with the settings gear', (
      tester,
    ) async {
      final app = await twoShoots(tester, size: size);

      for (final (name, screen) in [
        ('Book', BookScreen),
        ('Rifles', RiflesScreen),
        ('Shoot', null),
      ]) {
        await tab(app, name);
        if (screen != null) expect(find.byType(screen), findsOneWidget);
        expect(gear, findsOneWidget);
        // Top right.
        expect(tester.getTopRight(gear).dx, greaterThan(size.width - 16));
        expect(tester.getTopRight(gear).dy, lessThan(24));
        await app.tap(gear);
        expect(find.byType(SettingsScreen), findsOneWidget);
        expect(bar, findsNothing);
        expect(rail, findsNothing);
        await back(app);
        expect(find.byType(SettingsScreen), findsNothing);
      }
    });
  }

  testWidgets('phone: a Book row opens the series page over the tabs', (
    tester,
  ) async {
    final app = await twoShoots(tester);
    await tab(app, 'Book');
    await app.tap(bookRow('a'));

    expect(find.byType(SeriesPage), findsOneWidget);
    expect(bar, findsNothing);
    await app.tapText('Edit');
    expect(find.byType(PlotScreen), findsOneWidget);
    expect(bar, findsNothing);
    await back(app);
    expect(find.byType(SeriesPage), findsOneWidget);
    await back(app);
    expect(find.byType(BookScreen), findsOneWidget);
    expect(bar, findsOneWidget);
  });

  testWidgets('tablet: the Book and the series page are side by side', (
    tester,
  ) async {
    final app = await twoShoots(tester, size: tablet);
    await tab(app, 'Book');
    expect(find.text('Choose a shoot to see its results.'), findsOneWidget);

    await app.tap(bookRow('a'));
    expect(find.byType(BookScreen), findsOneWidget);
    expect(find.byType(SeriesPage), findsOneWidget);
    expect(rail, findsOneWidget);
    expect(
      tester.getTopRight(find.byType(BookScreen)).dx,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(SeriesPage)).dx),
    );
    expect(tester.widget<SeriesPage>(find.byType(SeriesPage)).seriesId, 'a');

    await app.tap(bookRow('b'));
    expect(tester.widget<SeriesPage>(find.byType(SeriesPage)).seriesId, 'b');

    await app.tapText('Edit');
    expect(find.byType(PlotScreen), findsOneWidget);
    expect(rail, findsNothing);
    await back(app);
    expect(find.byType(SeriesPage), findsOneWidget);
  });

  testWidgets('turning a tablet keeps the Book search', (tester) async {
    final app = await twoShoots(tester, size: const Size(960, 600));
    await tab(app, 'Book');
    await tester.enterText(find.byType(TextField), 'zz');
    await app.settle();

    tester.view.physicalSize = const Size(600, 960);
    await app.settle();

    expect(find.text('No series match.'), findsOneWidget);
    expect(bar, findsOneWidget);
  });

  // The message with Undo follows onto the plot screen.
  testWidgets('tablet: undoing a delete does not close the series being '
      'edited', (tester) async {
    final app = await twoShoots(tester, size: tablet);
    await tab(app, 'Book');
    await tester.drag(bookRow('b'), const Offset(-500, 0));
    await app.settle();
    await app.tap(bookRow('a'));
    await app.tapText('Edit');
    expect(find.byType(PlotScreen), findsOneWidget);

    await app.tap(find.widgetWithText(SnackBarAction, 'Undo'));

    expect(find.byType(PlotScreen), findsOneWidget);
    expect(app.container.read(seriesSessionProvider).value?.id, 'a');
    expect([for (final s in await app.finished()) s.id], ['a', 'b']);
  });

  for (final size in [phone, tablet]) {
    testWidgets('${size.width}: an empty Book offers both ways in', (
      tester,
    ) async {
      final app = App(tester);
      await app.returning();
      await app.pump(size: size);
      await tab(app, 'Book');

      expect(find.text('Your shoots will appear here.'), findsOneWidget);
      await app.tapText('Enter a past shoot');
      expect(find.byKey(const ValueKey('date')), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await app.settle();

      await app.tapText('New series');
      expect(find.byType(SeriesSheet), findsOneWidget);
      await app.tapText('600y');
      await app.tap(find.widgetWithText(FilledButton, 'Start'));
      expect(find.byType(PlotScreen), findsOneWidget);
      expect((await app.inProgress())!.entryMode, EntryMode.live);
    });
  }

  testWidgets('a finished shoot on Shoot shows its results', (tester) async {
    final app = await twoShoots(tester);

    expect(find.text('View results'), findsOneWidget);
    expect(find.text('Shoot again'), findsOneWidget);
    await app.tapText('View results');

    expect(find.byType(SeriesPage), findsOneWidget);
    expect(tester.widget<SeriesPage>(find.byType(SeriesPage)).seriesId, 'a');
    expect(find.byType(SeriesSheet), findsNothing);
    expect((await app.inProgress()), isNull);
    await back(app);

    await app.tap(find.byKey(const ValueKey('again-$label')));
    expect(find.byType(SeriesSheet), findsOneWidget);
    expect(find.byType(SeriesPage), findsNothing);
  });

  group('lays out', () {
    for (final size in shellSizes) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('${size.width}x${size.height} at $scale', (tester) async {
          final app = await twoShoots(tester, size: size, textScale: scale);
          expect(tester.takeException(), isNull);
          await app.tapText('View results');
          expect(tester.takeException(), isNull);
          await back(app);
          await tab(app, 'Book');
          // Below the filters on the smallest phone.
          await tester.scrollUntilVisible(
            bookRow('a'),
            100,
            scrollable: find
                .descendant(
                  of: find.byType(CustomScrollView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await app.tap(bookRow('a'));
          expect(tester.takeException(), isNull);
          if (size.width < 840) await back(app);
          await tab(app, 'Rifles');
          await app.tap(gear);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('targets are big enough and labelled', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await twoShoots(tester);

    for (final name in ['Shoot', 'Book', 'Rifles']) {
      await tab(app, name);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }
    handle.dispose();
  });
}
