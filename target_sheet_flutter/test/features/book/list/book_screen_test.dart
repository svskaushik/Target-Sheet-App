import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/series_repository.dart';
import 'package:target_sheet/features/book/list/book_screen.dart';
import 'package:target_sheet/features/shoot/shoot_providers.dart';
import 'package:target_sheet/rendering/target/target_view.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/state/session.dart';
import 'package:target_sheet/ui/theme.dart';
import 'package:targetsheet_core/core.dart';

import '../../../data/fakes/fake_repositories.dart';
import '../../../data/support.dart' show memoryDatabase;
import '../../shoot/support.dart' show rifle, shoot;

/// Noon local time, so that the day does not depend on the time zone.
final day1 = DateTime(2027, 2, 1, 12).toUtc();
final day2 = DateTime(2027, 2, 2, 12).toUtc();

class Book {
  Book(this.tester);

  final WidgetTester tester;
  final series = FakeSeriesRepository();
  final rifles = FakeRifleRepository();
  final opened = <String>[];
  late ProviderContainer container;

  Future<void> add(Series s) => tester.runAsync(() => series.saveSeries(s));

  Future<void> pump({
    Size size = const Size(390, 844),
    double textScale = 1,
    List<Series>? loaded,
  }) async {
    await mount(size: size, textScale: textScale, loaded: loaded);
    await settle();
  }

  Future<void> mount({
    Size size = const Size(390, 844),
    double textScale = 1,
    List<Series>? loaded,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        seriesRepositoryProvider.overrideWithValue(series),
        rifleRepositoryProvider.overrideWithValue(rifles),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        if (loaded != null)
          finishedSeriesProvider.overrideWith((_) => Stream.value(loaded)),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: lightTheme,
          home: BookScreen(onOpen: opened.add),
        ),
      ),
    );
  }

  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.tap(finder);
    await settle();
  }

  Future<List<Series>> finished() async =>
      (await tester.runAsync(() => series.watchFinished().first))!;

  Future<void> swipe(String id) async {
    await tester.drag(row(id), const Offset(-500, 0));
    await settle();
  }
}

Finder row(String id) => find.byKey(ValueKey('series-$id'));

Finder filter(String name) => find.byKey(ValueKey('filter-$name'));

Finder menuItem(String text) => find.widgetWithText(MenuItemButton, text);

void main() {
  /// Two on 2 Feb, one on 1 Feb.
  Future<Book> three(WidgetTester tester) async {
    final book = Book(tester);
    await tester.runAsync(() async {
      await book.rifles.save(rifle('r1').copyWith(name: 'Tikka'));
      await book.rifles.save(rifle('r2').copyWith(name: 'Musgrave'));
    });
    await book.add(
      shoot(
        'a',
        shotAt: day2,
        zones: ['V', '5', '4'],
      ).copyWith(title: 'Club shoot'),
    );
    await book.add(
      shoot(
        'b',
        faceId: 'icfra-tr-300y@2024',
        shotAt: day2.subtract(const Duration(hours: 1)),
        zones: ['5', '5'],
        rifleId: 'r2',
      ).copyWith(location: 'Bisley'),
    );
    await book.add(
      shoot(
        'c',
        shotAt: day1,
        zones: ['V'],
        rifleId: null,
      ).copyWith(notes: 'Gusty wind'),
    );
    return book;
  }

  testWidgets('lists by day, newest first, with the day total', (tester) async {
    final book = await three(tester);
    await book.pump();

    expect(find.text('Tue 2 Feb 2027'), findsOneWidget);
    expect(find.text('Mon 1 Feb 2027'), findsOneWidget);
    // 14.1 and 10.0 on the second.
    expect(find.text('Total 24.1'), findsOneWidget);
    expect(find.text('Total 5.1'), findsOneWidget);
    expect(
      tester.getTopLeft(row('a')).dy,
      lessThan(tester.getTopLeft(row('b')).dy),
    );
    expect(
      tester.getTopLeft(row('b')).dy,
      lessThan(tester.getTopLeft(row('c')).dy),
    );
    for (final text in [faceById('icfra-tr-600y@2024')!.label, '14.1']) {
      expect(
        find.descendant(of: row('a'), matching: find.text(text)),
        findsOneWidget,
      );
    }
    expect(find.textContaining('Tikka'), findsOneWidget);
    expect(find.textContaining('Musgrave'), findsOneWidget);
    expect(find.byType(TargetThumbnail), findsNWidgets(3));

    await book.tap(row('b'));
    expect(book.opened, ['b']);
  });

  testWidgets('names a deleted rifle', (tester) async {
    final book = await three(tester);
    await tester.runAsync(() => book.rifles.delete('r2'));
    await book.pump();

    expect(find.textContaining('Musgrave (deleted)'), findsOneWidget);
  });

  testWidgets('keeps a series on a target it does not know', (tester) async {
    final book = Book(tester);
    await book.add(
      shoot('a', zones: ['5']).copyWith(faceId: 'gone@1', faceLabel: 'Old'),
    );
    await book.pump();

    expect(row('a'), findsOneWidget);
    expect(find.text('Old'), findsOneWidget);
    expect(find.byType(TargetThumbnail), findsNothing);
  });

  testWidgets('says so when there is nothing yet', (tester) async {
    final book = Book(tester);
    await book.pump();

    expect(find.text('Your shoots will appear here.'), findsOneWidget);
  });

  testWidgets('filters by distance, rifle and target', (tester) async {
    final book = await three(tester);
    await book.pump();

    await book.tap(filter('distance'));
    await book.tap(menuItem('300 yd'));
    expect(row('b'), findsOneWidget);
    expect(row('a'), findsNothing);
    expect(find.text('Total 10.0'), findsOneWidget);
    await book.tap(filter('distance'));
    await book.tap(menuItem('All distances'));

    await book.tap(filter('rifle'));
    await book.tap(menuItem('Tikka'));
    expect(row('a'), findsOneWidget);
    expect(row('b'), findsNothing);
    expect(row('c'), findsNothing);
    await book.tap(filter('rifle'));
    await book.tap(menuItem('All rifles'));

    await book.tap(filter('body'));
    await book.tap(menuItem('ICFRA / NRAA'));
    expect(row('a'), findsOneWidget);
    expect(row('c'), findsOneWidget);
  });

  testWidgets('searches title, location and notes', (tester) async {
    final book = await three(tester);
    await book.pump();

    for (final (typed, id) in [('CLUB', 'a'), ('bisl', 'b'), ('gust', 'c')]) {
      await tester.enterText(find.byType(TextField), typed);
      await book.settle();
      for (final other in ['a', 'b', 'c']) {
        expect(row(other), other == id ? findsOneWidget : findsNothing);
      }
    }

    await tester.enterText(find.byType(TextField), 'nothing like it');
    await book.settle();
    expect(find.text('No series match.'), findsOneWidget);
    await book.tap(find.text('Show all'));
    expect(row('a'), findsOneWidget);
    expect(row('c'), findsOneWidget);
  });

  testWidgets('swipe deletes, and Undo brings back the shots', (tester) async {
    final book = await three(tester);
    await book.pump();

    await book.swipe('a');
    expect(row('a'), findsNothing);
    expect((await book.finished()).map((s) => s.id), ['b', 'c']);

    await book.tap(find.text('Undo'));
    expect(row('a'), findsOneWidget);
    final back = (await book.finished()).first;
    expect(back.id, 'a');
    expect(back.shots, hasLength(3));
  });

  testWidgets('the Undo message goes after ten seconds', (tester) async {
    final book = await three(tester);
    await book.pump();

    await book.swipe('a');
    await tester.pump(const Duration(seconds: 11));
    await book.settle();

    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('deleting the series being edited closes it', (tester) async {
    final book = await three(tester);
    await book.pump();
    final session = book.container.read(seriesSessionProvider.notifier);
    // Not in runAsync: the save queue lives on the test's clock.
    final opening = session.openForEdit('a');
    await book.settle();
    await opening;

    await book.swipe('a');

    expect(book.container.read(seriesSessionProvider).value, isNull);
    expect((await book.finished()).map((s) => s.id), ['b', 'c']);
  });

  testWidgets('lists deleted series and restores them', (tester) async {
    final book = await three(tester);
    await tester.runAsync(() async {
      await book.series.saveSeries(
        shoot('open', status: SeriesStatus.inProgress, zones: ['5']),
      );
      await book.series.deleteSeries('open');
      await book.series.deleteSeries('a');
    });
    await book.pump();
    book.container.listen(seriesSessionProvider, (_, _) {});
    await book.settle();

    await book.tap(find.byTooltip('More'));
    await book.tap(menuItem('Recently deleted'));
    expect(row('a'), findsOneWidget);
    expect(row('open'), findsOneWidget);

    await book.tap(find.byKey(const ValueKey('restore-open')));
    expect(row('open'), findsNothing);
    expect(book.container.read(seriesSessionProvider).value?.id, 'open');

    await book.tap(find.byKey(const ValueKey('restore-a')));
    expect(find.text('Nothing deleted.'), findsOneWidget);
    expect((await book.finished()).map((s) => s.id), ['a', 'b', 'c']);
  });

  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(820, 1180),
    Size(1180, 820),
  ]) {
    testWidgets('fits $size at 200% text', (tester) async {
      final book = await three(tester);
      await book.pump(size: size, textScale: 2);

      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        row('c'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }

  testWidgets(
    'loads, filters and builds 500 series in under 500 ms',
    tags: 'timing',
    (tester) async {
      final db = memoryDatabase();
      final stored = DriftSeriesRepository(db);
      await tester.runAsync(() async {
        for (var i = 0; i < 500; i++) {
          await stored.saveSeries(
            shoot(
              's$i',
              rifleId: null,
              faceId: i.isEven ? 'icfra-tr-600y@2024' : 'icfra-tr-300y@2024',
              shotAt: day1.subtract(Duration(hours: 8 * i)),
              zones: List.filled(12, '5'),
            ),
          );
        }
      });
      final book = Book(tester);
      // Single frames, so that the harness's waiting is not counted.
      Future<void> filterTo300() async {
        await tester.pump();
        await tester.tap(filter('distance'));
        await tester.pump();
        await tester.tap(menuItem('300 yd'));
        await tester.pump();
        // A menu runs its choice after the frame that closes it.
        await tester.pump();
      }

      // Once over two series first, so that compiling the code is not counted.
      final few = (await tester.runAsync(() => stored.watchFinished().first))!;
      await book.mount(loaded: few.sublist(0, 2));
      await filterTo300();
      await tester.pumpWidget(const SizedBox());

      // The best of three: the other test files share this machine, and a busy
      // moment says nothing about the list.
      var best = const Duration(days: 1);
      for (var run = 0; run < 3; run++) {
        await tester.pumpWidget(const SizedBox());
        final watch = Stopwatch()..start();
        final loaded = (await tester.runAsync(
          () => stored.watchFinished().first,
        ))!;
        await book.mount(loaded: loaded);
        await filterTo300();
        watch.stop();
        if (watch.elapsed < best) best = watch.elapsed;

        expect(loaded.expand((s) => s.shots), hasLength(6000));
        expect(row('s1'), findsOneWidget);
        expect(row('s0'), findsNothing);
      }
      expect(best.inMilliseconds, lessThan(500));
      await tester.runAsync(db.close);
    },
  );
}
