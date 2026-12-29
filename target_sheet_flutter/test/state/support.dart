import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/state/save_queue.dart';
import 'package:target_sheet/state/session.dart';
import 'package:targetsheet_core/core.dart';

import '../data/fakes/fake_repositories.dart';

const icfra600 = 'icfra-tr-600y@2024';

/// A session over fake repositories. Passing the same fakes to a second one is
/// a restart of the app.
class Harness {
  Harness({
    FakeSeriesRepository? series,
    FakeRifleRepository? rifles,
    FakeSettingsRepository? settings,
  }) : settings = settings ?? FakeSettingsRepository(),
       series = series ?? FakeSeriesRepository(),
       rifles = rifles ?? FakeRifleRepository() {
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        seriesRepositoryProvider.overrideWithValue(this.series),
        rifleRepositoryProvider.overrideWithValue(this.rifles),
        sightRecordRepositoryProvider.overrideWithValue(sights),
        settingsRepositoryProvider.overrideWithValue(this.settings),
      ],
    );
    container.listen(seriesSessionProvider, (_, _) {});
    container.listen(saveStateProvider, (_, next) => saveStates.add(next));
  }

  final FakeSeriesRepository series;
  final FakeRifleRepository rifles;
  final FakeSettingsRepository settings;
  final sights = FakeSightRecordRepository();
  final saveStates = <SaveState>[];
  late final ProviderContainer container;

  Future<int> sinceExport() async =>
      (await settings.watch().first).seriesSinceExport;

  SeriesSession get session => container.read(seriesSessionProvider.notifier);
  SaveQueue get queue => container.read(saveStateProvider.notifier);
  SaveState get saveState => container.read(saveStateProvider);
  Series get open => container.read(seriesSessionProvider).value!;
  Series? get openOrNull => container.read(seriesSessionProvider).value;

  Future<Series?> load() => container.read(seriesSessionProvider.future);

  /// What the repository holds once the writes have finished.
  Future<Series?> stored([String? id]) async {
    final wanted = id ?? open.id;
    await queue.settle();
    return series.byId(wanted);
  }

  /// The open series is what was saved, apart from the time of saving.
  Future<void> expectSaved() async {
    final saved = await stored();
    expect(saved!.copyWith(updatedAt: open.updatedAt), open);
    expect(saveState, SaveState.saved);
  }

  Future<void> start({
    EntryMode mode = EntryMode.live,
    String faceId = icfra600,
    TargetSystem system = TargetSystem.handMarked,
    int countingShots = 10,
    int convertibleSighters = 2,
    Rifle? rifle,
    String? ammunitionId,
  }) => session.start(
    mode: mode,
    faceId: faceId,
    targetSystem: system,
    countingShots: countingShots,
    convertibleSighters: convertibleSighters,
    rifle: rifle,
    ammunitionId: ammunitionId,
  );
}

final t0 = DateTime.utc(2027, 2, 1);

Rifle rifle(String id, {int clicks = 4, double bulletMm = 7.82}) => Rifle(
  id: id,
  createdAt: t0,
  updatedAt: t0,
  name: id,
  clicksPerMoa: clicks,
  bulletDiameterMm: bulletMm,
);

SightRecord record(
  String id, {
  double elev = 12.25,
  double wind = -0.5,
  String? ammunitionId,
}) => SightRecord(
  id: id,
  createdAt: t0,
  updatedAt: t0,
  rifleId: 'r1',
  ammunitionId: ammunitionId,
  distanceValue: 600,
  distanceUnit: DistanceUnit.yd,
  elevationMoa: elev,
  windZeroMoa: wind,
  recordedAt: t0,
);
