import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/features/onboarding/first_run_screen.dart';
import 'package:target_sheet/features/settings/settings_screen.dart';
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/ui/value_stepper.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/fakes/fake_repositories.dart';
import '../../ui/harness.dart';

class _Failing extends FakeSettingsRepository {
  @override
  Future<void> save(AppSettings s) async => throw StateError('full');
}

void main() {
  late FakeSettingsRepository settings;

  Future<void> pump(
    WidgetTester tester, {
    Widget home = const SettingsScreen(),
    Size size = const Size(390, 844),
    double textScale = 1,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
        child: MaterialApp(
          theme: theme ?? themes['light'],
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: app!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  setUp(() => settings = FakeSettingsRepository());

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }

  Future<AppSettings> stored(WidgetTester tester) async =>
      (await tester.runAsync(() => settings.watch().first))!;

  testWidgets('every switch saves', (tester) async {
    await pump(tester);
    for (final label in [
      'Quiet mode',
      'Suggest elevation',
      'Suggest wind',
      'Left-handed',
      'Keep screen awake',
      'Vibration',
    ]) {
      await tap(tester, find.text(label));
    }
    expect(
      await stored(tester),
      const AppSettings(
        quietMode: true,
        suggestElevation: false,
        suggestWind: true,
        leftHanded: true,
        keepAwake: false,
        haptics: false,
      ),
    );
  });

  testWidgets('theme and default target and shots save', (tester) async {
    await pump(tester);
    for (final label in ['Sunlight', 'DCRA', 'm', '15']) {
      await tap(tester, find.text(label));
    }
    var s = await stored(tester);
    expect(s.theme, ThemeChoice.sunlight);
    expect(s.defaultBody, RuleBody.dcra);
    expect(s.defaultUnit, DistanceUnit.m);
    expect(s.defaultCountingShots, 15);

    await tap(tester, find.text('Other'));
    final stepper = find.byType(ValueStepper);
    await tap(
      tester,
      find.descendant(of: stepper, matching: find.byIcon(Icons.add)),
    );
    s = await stored(tester);
    expect(s.defaultCountingShots, 16);
    expect(tester.widget<ValueStepper>(stepper).text, '16');
  });

  testWidgets('shows what is stored', (tester) async {
    await settings.save(
      const AppSettings(quietMode: true, defaultCountingShots: 12),
    );
    await pump(tester);
    final quiet = find.widgetWithText(SwitchListTile, 'Quiet mode');
    expect(tester.widget<SwitchListTile>(quiet).value, isTrue);
    expect(tester.widget<ValueStepper>(find.byType(ValueStepper)).text, '12');
  });

  testWidgets('a failed save is said', (tester) async {
    settings = _Failing();
    await pump(tester);
    await tap(tester, find.text('Quiet mode'));
    expect(find.text('Not saved. Storage may be full.'), findsOneWidget);
  });

  testWidgets('the rules notice is the one from the first run', (tester) async {
    await pump(tester, home: const FirstRunScreen());
    final notice = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .singleWhere((t) => t.startsWith('Many associations'));
    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester);
    await tap(tester, find.text('Rules notice'));
    expect(find.text(notice), findsOneWidget);
  });

  testWidgets('about shows the version of pubspec.yaml', (tester) async {
    final version = RegExp(
      r'^version: ([^+\s]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)!;
    await pump(tester);
    await tester.ensureVisible(find.text('Version $version'));
    await tap(tester, find.text('Licences'));
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('the blank sheets and backup of M4 are not offered', (
    tester,
  ) async {
    await pump(tester);
    expect(find.textContaining('Blank'), findsNothing);
    expect(find.textContaining('Back up'), findsNothing);
  });

  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(820, 1180),
    Size(1180, 820),
  ]) {
    testWidgets('fits $size at 200% text in every theme', (tester) async {
      for (final theme in themes.values) {
        await pump(tester, size: size, textScale: 2, theme: theme);
        await tester.scrollUntilVisible(
          find.text('Licences'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
