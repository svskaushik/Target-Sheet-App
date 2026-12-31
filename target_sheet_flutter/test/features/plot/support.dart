import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/features/plot/plot_providers.dart';
import 'package:target_sheet/features/plot/plot_screen.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/state/save_queue.dart';
import 'package:target_sheet/state/session.dart';
import 'package:target_sheet/ui/theme.dart';
import 'package:target_sheet/ui/value_stepper.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/fakes/fake_repositories.dart';

export '../../state/support.dart' show icfra600, record, rifle;

const phone = Size(390, 844);
const smallPhone = Size(320, 568);
const target = ValueKey('target');

/// The plot screen over fake repositories, pushed on a home page so that
/// leaving it can be seen.
class Plot {
  Plot(this.tester) {
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        seriesRepositoryProvider.overrideWithValue(series),
        rifleRepositoryProvider.overrideWithValue(rifles),
        ammunitionRepositoryProvider.overrideWithValue(ammunition),
        sightRecordRepositoryProvider.overrideWithValue(sights),
        settingsRepositoryProvider.overrideWithValue(settings),
        wakeLockProvider.overrideWithValue((on) async => awake.add(on)),
      ],
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') vibrations++;
        return null;
      },
    );
  }

  final WidgetTester tester;
  final series = FakeSeriesRepository();
  final rifles = FakeRifleRepository();
  final ammunition = FakeAmmunitionRepository();
  final sights = FakeSightRecordRepository();
  final settings = FakeSettingsRepository();
  final awake = <bool>[];
  int vibrations = 0;
  late final ProviderContainer container;

  SeriesSession get session => container.read(seriesSessionProvider.notifier);
  Series get open => container.read(seriesSessionProvider).value!;
  Series? get openOrNull => container.read(seriesSessionProvider).value;
  Shot get last => open.shots.last;
  TargetFace get face => faceById(open.faceId)!;

  Future<void> set(AppSettings s) => settings.save(s);

  Future<void> start({
    EntryMode mode = EntryMode.live,
    String faceId = 'icfra-tr-600y@2024',
    int countingShots = 10,
    int convertibleSighters = 2,
    Rifle? rifle,
  }) => real(() async {
    container.listen(seriesSessionProvider, (_, _) {});
    await container.read(seriesSessionProvider.future);
    if (rifle != null) await rifles.save(rifle);
    await session.start(
      mode: mode,
      faceId: faceId,
      targetSystem: TargetSystem.handMarked,
      countingShots: countingShots,
      convertibleSighters: convertibleSighters,
      rifle: rifle,
    );
  });

  /// Reading a stream's first value only completes outside the fake clock.
  Future<void> real(Future<void> Function() body) async {
    await tester.runAsync(body);
  }

  /// Waits for the saves asked for so far.
  Future<void> flush() =>
      real(() => container.read(saveStateProvider.notifier).settle());

  Future<void> pump({Size size = phone, double textScale = 1}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: lightTheme,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: app!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PlotScreen()),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle();
  }

  /// Where [p] is on the screen in the fit view.
  Offset at(ModelPoint p) {
    final box = tester.getRect(find.byKey(target));
    return box.topLeft + ViewTransform.fit(box.size, face).toCanvas(p);
  }

  /// Settles, including the work queued on the real clock by the setup.
  Future<void> settle() async {
    for (var i = 0; i < 2; i++) {
      await tester.pumpAndSettle();
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    }
    await tester.pumpAndSettle();
  }

  /// Closes the sheet or dialog on top.
  Future<void> dismiss() async {
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await settle();
  }

  Future<void> tapAt(ModelPoint p) async {
    await tester.tapAt(at(p));
    await settle();
  }

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await settle();
  }

  Future<void> tapText(String text) => tap(find.text(text).last);

  /// The strip chip of the shot at [index].
  Future<void> openShot(int index) => tap(find.byKey(ValueKey('shot-$index')));

  Future<void> value(String zone) => tap(
    find.descendant(
      of: find.byKey(const ValueKey('values')),
      matching: find.text(zone),
    ),
  );

  Future<void> call(String symbol) => tap(
    find.descendant(
      of: find.byKey(const ValueKey('calls')),
      matching: find.text(symbol),
    ),
  );

  Finder stepper(String label) =>
      find.byWidgetPredicate((w) => w is ValueStepper && w.label == label);

  Future<void> step(String label, IconData icon) =>
      tap(find.descendant(of: stepper(label), matching: find.byIcon(icon)));

  /// Wind is a number in a box, then the side it is on: `2.5L`.
  Future<void> type(String label, String text) async {
    final value = find.descendant(
      of: stepper(label),
      matching: find.byType(InkWell),
    );
    // The middle of three: minus, value, plus.
    await tap(value.at(1));
    if (label == 'Wind') {
      await tester.enterText(
        find.byType(TextField),
        text.replaceAll(RegExp('[LRlr ]'), ''),
      );
      await tapText(text.toUpperCase().contains('R') ? 'Right' : 'Left');
      return;
    }
    await tester.enterText(
      find.descendant(of: stepper(label), matching: find.byType(TextField)),
      text,
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  String? stepperText(String label) =>
      tester.widget<ValueStepper>(stepper(label)).text;

  Future<void> more(String item) async {
    await tapText('More');
    await tapText(item);
  }
}
