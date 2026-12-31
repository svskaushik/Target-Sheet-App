import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/features/rifles/rifles_screen.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/state/rifles_providers.dart';
import 'package:target_sheet/ui/theme.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/fakes/fake_repositories.dart';
import '../shoot/support.dart' show rifle, shoot, sizes, t0;

/// Before now, so a setting added by hand is newer.
final past = DateTime.utc(2025, 3, 12);

SightRecord record(
  String id, {
  double elev = 12.25,
  int distance = 600,
  String? ammunitionId,
  String? sourceSeriesId,
  String aperture = '',
  String note = '',
  DateTime? recordedAt,
}) => SightRecord(
  id: id,
  createdAt: t0,
  updatedAt: t0,
  rifleId: 'r1',
  ammunitionId: ammunitionId,
  distanceValue: distance,
  distanceUnit: DistanceUnit.yd,
  elevationMoa: elev,
  windZeroMoa: -0.5,
  aperture: aperture,
  note: note,
  sourceSeriesId: sourceSeriesId,
  recordedAt: recordedAt ?? past,
);

class FailingRifles extends FakeRifleRepository {
  bool fail = false;

  @override
  Future<void> save(Rifle r) async {
    if (fail) throw StateError('full');
    await super.save(r);
  }
}

class Screen {
  Screen(this.tester);

  final WidgetTester tester;
  final series = FakeSeriesRepository();
  final rifles = FailingRifles();
  final ammunition = FakeAmmunitionRepository();
  final sights = FakeSightRecordRepository();
  final settings = FakeSettingsRepository();
  late ProviderContainer container;

  Future<void> pump({
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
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
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(theme: lightTheme, home: const RiflesScreen()),
      ),
    );
    await settle();
  }

  Future<void> settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle();
  }

  Future<void> tapText(String text) => tap(find.text(text).last);

  Future<void> type(String key, String text) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.enterText(find.byKey(ValueKey(key)), text);
    await tester.pumpAndSettle();
  }

  Future<T> read<T>(Stream<T> stream) async {
    late T value;
    await tester.runAsync(() async => value = await stream.first);
    return value;
  }

  Future<List<SightRecord>> records([String id = 'r1']) =>
      read(sights.watchForRifle(id));

  Future<void> withRifle() => rifles.save(rifle('r1').copyWith(name: 'Tikka'));

  Future<void> ammo(String id, String name) => ammunition.save(
    Ammunition(id: id, createdAt: t0, updatedAt: t0, name: name),
  );

  Future<void> openRifle() async {
    await withRifle();
    await pump();
    await tapText('Tikka');
  }
}

/// No numeric or text field may swallow a stylus: every one of them.
void expectNoHandwriting(WidgetTester tester) {
  final fields = tester.widgetList<TextField>(find.byType(TextField));
  expect(fields, isNotEmpty);
  for (final field in fields) {
    expect(field.stylusHandwritingEnabled, isFalse, reason: '${field.key}');
  }
}

final addSetting = find.byTooltip('Add setting');
final save = find.widgetWithText(FilledButton, 'Save');

void main() {
  test(
    'lookup: exact, then any ammunition, never another rifle or distance',
    () async {
      final sights = FakeSightRecordRepository();
      const at600 = Distance(600, DistanceUnit.yd);
      await sights.add(record('exact', ammunitionId: 'a1', elev: 11));
      await sights.add(
        record(
          'newer',
          ammunitionId: 'a2',
          elev: 12,
          recordedAt: past.add(const Duration(days: 1)),
        ),
      );

      final exact = await sights.current(
        rifleId: 'r1',
        ammunitionId: 'a1',
        distance: at600,
      );
      expect((exact!.record.id, exact.otherAmmunition), ('exact', false));
      final other = await sights.current(
        rifleId: 'r1',
        ammunitionId: 'a3',
        distance: at600,
      );
      expect((other!.record.id, other.otherAmmunition), ('newer', true));
      expect(await sights.current(rifleId: 'r2', distance: at600), isNull);
      expect(
        await sights.current(
          rifleId: 'r1',
          distance: const Distance(600, DistanceUnit.m),
        ),
        isNull,
      );
    },
  );

  testWidgets('a first rifle is added from the empty screen', (tester) async {
    final screen = Screen(tester);
    await screen.pump();

    await screen.tapText('Add rifle');
    expectNoHandwriting(tester);
    await screen.type('name', 'Tikka');
    await screen.type('clicks', '8');
    await screen.type('bullet', '7,82');
    await screen.type('notes', 'F/TR');
    await screen.tap(save);

    final stored = (await screen.read(screen.rifles.watchAll())).single;
    expect(stored.name, 'Tikka');
    expect(stored.clicksPerMoa, 8);
    expect(stored.bulletDiameterMm, 7.82);
    expect(stored.notes, 'F/TR');
    expect(find.text('Tikka'), findsOneWidget);
  });

  testWidgets('a rifle without a name or with no clicks is not saved', (
    tester,
  ) async {
    final screen = Screen(tester);
    await screen.pump();

    await screen.tapText('Add rifle');
    await screen.type('clicks', '0');
    await screen.tap(save);

    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter a whole number above 0.'), findsOneWidget);
    expect(await screen.read(screen.rifles.watchAll()), isEmpty);
  });

  testWidgets('a setting is added by hand', (tester) async {
    final screen = Screen(tester);
    await screen.ammo('a1', '155 gr');
    await screen.openRifle();
    expect(
      find.text('Finish a series, or add a setting by hand.'),
      findsOneWidget,
    );

    await screen.tap(addSetting);
    expectNoHandwriting(tester);
    await screen.tapText('600y');
    await screen.type('elevation', '11.25');
    await screen.type('wind', '0.5');
    await screen.tapText('Left');
    await screen.type('aperture', '1.1');
    await screen.tapText('155 gr');
    await screen.type('note', 'Calm');
    await screen.tap(save);

    final r = (await screen.records()).single;
    expect((r.distanceValue, r.distanceUnit), (600, DistanceUnit.yd));
    expect(r.elevationMoa, 11.25);
    expect(r.windZeroMoa, -0.5);
    expect(r.aperture, '1.1');
    expect(r.ammunitionId, 'a1');
    expect(r.note, 'Calm');
    expect(r.sourceSeriesId, isNull);
    expect(r.recordedAt.isUtc, isTrue);
    expect(DateTime.now().difference(r.recordedAt).inMinutes, 0);
    expect(find.text('600y'), findsOneWidget);
    expect(find.textContaining('el 11.25 · wind 0.5L'), findsOneWidget);
  });

  testWidgets('wind needs a side, and elevation and distance a number', (
    tester,
  ) async {
    final screen = Screen(tester);
    await screen.openRifle();

    await screen.tap(addSetting);
    await screen.type('wind', '2');
    await screen.tap(save);
    expect(find.text('Enter a distance.'), findsOneWidget);
    expect(find.text('Enter the elevation.'), findsOneWidget);
    expect(find.text('Choose Left or Right.'), findsOneWidget);

    await screen.type('distance', '600');
    await screen.type('elevation', '11');
    await screen.type('wind', '2R');
    await screen.tap(save);
    expect(find.text('Enter a number.'), findsOneWidget);
    expect(await screen.records(), isEmpty);

    await screen.type('wind', '2');
    await screen.tapText('Right');
    await screen.tap(save);
    expect((await screen.records()).single.windZeroMoa, 2);
  });

  testWidgets('one line per distance, the newest, with its history', (
    tester,
  ) async {
    final screen = Screen(tester);
    await screen.series.saveSeries(shoot('s1'));
    await screen.sights.add(
      record('old', elev: 10, sourceSeriesId: 's1', aperture: '1.2'),
    );
    await screen.sights.add(
      record('new', elev: 11, recordedAt: past.add(const Duration(days: 1))),
    );
    await screen.sights.add(record('short', elev: 4, distance: 300));
    await screen.openRifle();

    expect(find.textContaining('el 11 ·'), findsOneWidget);
    expect(find.textContaining('el 10 ·'), findsNothing);
    expect(
      tester.getTopLeft(find.text('300y')).dy,
      lessThan(tester.getTopLeft(find.text('600y')).dy),
    );

    await screen.tapText('600y');
    expect(find.textContaining('el 11 ·'), findsOneWidget);
    expect(find.textContaining('el 10 ·'), findsOneWidget);
    expect(find.textContaining('From ICFRA'), findsOneWidget);
    expect(find.textContaining('Added by hand'), findsOneWidget);

    await screen.tap(find.byTooltip('Delete setting').first);
    expect(find.textContaining('el 11 ·'), findsNothing);
    await screen.tapText('Undo');
    expect(find.textContaining('el 11 ·'), findsOneWidget);

    // Adding from here starts at this distance.
    await screen.tap(addSetting);
    await screen.type('elevation', '11.5');
    await screen.tap(save);
    final newest = (await screen.records()).first;
    expect((newest.distanceValue, newest.elevationMoa), (600, 11.5));
  });

  testWidgets('deleting a used rifle keeps its series readable', (
    tester,
  ) async {
    final screen = Screen(tester);
    await screen.series.saveSeries(shoot('s1', zones: ['5']));
    await screen.openRifle();

    await screen.tap(find.byTooltip('Rifle details'));
    await screen.tapText('Delete rifle');

    expect(await screen.read(screen.rifles.watchAll()), isEmpty);
    final kept = (await screen.read(screen.series.watchFinished())).single;
    expect(kept.rifleId, 'r1');
    String? label;
    await tester.runAsync(() async {
      screen.container.listen(rifleLabelProvider('r1'), (_, _) {});
      label = await screen.container.read(rifleLabelProvider('r1').future);
    });
    expect(label, 'Tikka (deleted)');

    await screen.tapText('Undo');
    expect(find.text('Tikka'), findsOneWidget);
  });

  testWidgets('ammunition is added, renamed, deleted and restored', (
    tester,
  ) async {
    final screen = Screen(tester);
    await screen.sights.add(record('s1', ammunitionId: 'a1'));
    await screen.ammo('a1', '155 gr');
    await screen.openRifle();
    await screen.tap(find.byTooltip('Rifle details'));

    await screen.tapText('Add ammunition');
    expectNoHandwriting(tester);
    await screen.type('ammunition', '185 gr');
    await screen.tapText('OK');
    await screen.tapText('155 gr');
    await screen.type('ammunition', '155 gr Sierra');
    await screen.tapText('OK');
    var names = await screen.read(screen.ammunition.watchAll());
    expect(names.map((a) => a.name), ['155 gr Sierra', '185 gr']);

    await screen.tap(find.byTooltip('Delete 155 gr Sierra'));
    names = await screen.read(screen.ammunition.watchAll());
    expect(names.map((a) => a.name), ['185 gr']);

    await screen.tap(find.byType(BackButton));
    expect(find.textContaining('155 gr Sierra (deleted)'), findsOneWidget);
  });

  testWidgets('a failed save keeps the form and says so', (tester) async {
    final screen = Screen(tester);
    await screen.pump();
    await screen.tapText('Add rifle');
    await screen.type('name', 'Tikka');
    screen.rifles.fail = true;
    await screen.tap(save);
    expect(find.text('Not saved. Storage may be full.'), findsOneWidget);
    screen.rifles.fail = false;
    await screen.tapText('Try again');
    expect(await screen.read(screen.rifles.watchAll()), hasLength(1));
  });

  testWidgets('the unit starts from the settings', (tester) async {
    final screen = Screen(tester);
    await screen.settings.save(const AppSettings(defaultUnit: DistanceUnit.m));
    await screen.openRifle();
    await screen.tap(addSetting);
    await screen.type('distance', '500');
    await screen.type('elevation', '9');
    await screen.tap(save);
    expect((await screen.records()).single.distanceUnit, DistanceUnit.m);
  });

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('every page fits $size at $scale', (tester) async {
        final screen = Screen(tester);
        await screen.ammo('a1', 'Handloads 155 grain Sierra MatchKing');
        await screen.withRifle();
        await screen.sights.add(
          record(
            's1',
            ammunitionId: 'a1',
            aperture: '1.1',
            note: 'A long note about the light and the wind on the day',
          ),
        );
        await screen.pump(size: size, scale: scale);
        final handle = tester.ensureSemantics();

        Future<void> check() async {
          // A control scrolled half out of view is not a small target.
          for (final s in tester.stateList<ScrollableState>(
            find.byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            ),
          )) {
            s.position.jumpTo(0);
          }
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }

        await check();
        await screen.tapText('Tikka');
        await check();
        await screen.tapText('600y');
        await check();
        await screen.tap(addSetting);
        await check();
        await screen.tap(save);
        await screen.tap(find.byType(BackButton));
        await screen.tap(find.byType(BackButton));
        await screen.tap(find.byTooltip('Rifle details'));
        await check();
        handle.dispose();
      });
    }
  }
}
