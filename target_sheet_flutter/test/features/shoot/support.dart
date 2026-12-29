import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/features/plot/plot_providers.dart';
import 'package:target_sheet/main.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/state/save_queue.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/fakes/fake_repositories.dart';
import '../../state/support.dart' show rifle, t0;

export '../../state/support.dart' show record, rifle, t0;

const phone = Size(390, 844);

/// The five sizes of 04 section 1.
const sizes = [
  phone,
  Size(320, 568),
  Size(844, 390),
  Size(820, 1180),
  Size(1180, 820),
];

/// The whole app over fake repositories.
class App {
  App(this.tester, {this.startup});

  final WidgetTester tester;

  /// Replaces the purge at app start.
  final Future<void> Function()? startup;

  final series = FakeSeriesRepository();
  final rifles = FakeRifleRepository();
  final ammunition = FakeAmmunitionRepository();
  final sights = FakeSightRecordRepository();
  final settings = FakeSettingsRepository();
  int startups = 0;
  late ProviderContainer container;

  /// Past the first run, with "My rifle" as the default.
  Future<void> returning({AppSettings? with_}) async {
    await rifles.save(rifle('r1').copyWith(name: 'My rifle'));
    await settings.save(
      with_ ??
          const AppSettings(
            rulesNoticeSeen: true,
            defaultBody: RuleBody.icfra,
            defaultRifleId: 'r1',
          ),
    );
  }

  Future<void> pump({Size size = phone, double textScale = 1}) async {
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
        ammunitionRepositoryProvider.overrideWithValue(ammunition),
        sightRecordRepositoryProvider.overrideWithValue(sights),
        settingsRepositoryProvider.overrideWithValue(settings),
        wakeLockProvider.overrideWithValue((_) async {}),
        startupProvider.overrideWith((_) {
          startups++;
          return startup?.call() ?? Future.value();
        }),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TargetSheetApp(),
      ),
    );
    await settle();
  }

  /// Reading a stream's first value only completes outside the fake clock.
  Future<void> real(Future<void> Function() body) async {
    await tester.runAsync(body);
  }

  /// Lets the real clock run between frames first: until it has, a spinner
  /// keeps turning and pumpAndSettle would not return.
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

  Future<List<Series>> finished() async {
    late List<Series> all;
    await real(() async {
      await container.read(saveStateProvider.notifier).settle();
      all = await series.watchFinished().first;
    });
    return all;
  }

  Future<Series?> inProgress() async {
    Series? open;
    await real(() async {
      await container.read(saveStateProvider.notifier).settle();
      open = await series.watchInProgress().first;
    });
    return open;
  }

  Future<AppSettings> storedSettings() async {
    late AppSettings stored;
    await real(() async => stored = await settings.watch().first);
    return stored;
  }

  Future<List<Rifle>> storedRifles() async {
    late List<Rifle> stored;
    await real(() async => stored = await rifles.watchAll().first);
    return stored;
  }
}

/// A stored series with [zones] as signalled values.
Series shoot(
  String id, {
  String faceId = 'icfra-tr-600y@2024',
  SeriesStatus status = SeriesStatus.finished,
  DateTime? shotAt,
  List<String> zones = const [],
  int countingShots = 10,
  int convertibleSighters = 2,
  String? rifleId = 'r1',
  TargetSystem system = TargetSystem.handMarked,
}) {
  final face = faceById(faceId)!;
  return Series(
    id: id,
    createdAt: t0,
    updatedAt: t0,
    status: status,
    entryMode: EntryMode.live,
    shotAt: shotAt ?? t0,
    faceId: faceId,
    faceLabel: face.label,
    distanceValue: face.distance.value,
    distanceUnit: face.distance.unit,
    targetSystem: system,
    gaugeMm: 7.82,
    clicksPerMoa: 4,
    convertibleSighters: convertibleSighters,
    countingShots: countingShots,
    sightersDone: true,
    rifleId: rifleId,
    shots: [
      for (final (i, zone) in zones.indexed)
        Shot(
          id: '$id-$i',
          createdAt: t0,
          updatedAt: t0,
          seriesId: id,
          seq: i,
          kind: ShotKind.scoring,
          signalledZone: zone,
        ),
    ],
  );
}
