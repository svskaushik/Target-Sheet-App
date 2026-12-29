import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/features/onboarding/first_run_screen.dart';
import 'package:target_sheet/features/shoot/shoot_screen.dart';
import 'package:target_sheet/ui/theme.dart';
import 'package:targetsheet_core/core.dart';

import '../shoot/support.dart';

const notice =
    'Many associations restrict phones and score-recording apps on the firing '
    'point during competition. Check your match rules and ask the organisers '
    'before using TargetSheet live. You can always enter a shoot afterwards.';

final agree = find.widgetWithText(FilledButton, 'I understand');

void main() {
  testWidgets('one screen, then straight to Shoot with a rifle', (
    tester,
  ) async {
    final app = App(tester);
    await app.pump();

    expect(find.byType(FirstRunScreen), findsOneWidget);
    expect(find.text(notice), findsOneWidget);
    expect(find.text('Which targets do you shoot?'), findsOneWidget);
    expect(tester.widget<FilledButton>(agree).onPressed, isNull);
    await app.tapText('DCRA');
    await app.tap(agree);

    expect(find.byType(ShootScreen), findsOneWidget);
    final rifle = (await app.storedRifles()).single;
    expect(rifle.name, 'My rifle');
    final settings = await app.storedSettings();
    expect(settings.rulesNoticeSeen, isTrue);
    expect(settings.defaultBody, RuleBody.dcra);
    expect(settings.defaultRifleId, rifle.id);
  });

  testWidgets('it shows once', (tester) async {
    final app = App(tester);
    await app.returning();
    await app.pump();

    expect(find.byType(FirstRunScreen), findsNothing);
    expect(find.byType(ShootScreen), findsOneWidget);
  });

  testWidgets('a rifle already there is not doubled', (tester) async {
    final app = App(tester);
    await app.real(() => app.rifles.save(rifle('r1')));
    await app.pump();
    await app.tapText('NRA UK');
    await app.tap(agree);

    expect((await app.storedRifles()).single.id, 'r1');
    expect((await app.storedSettings()).defaultRifleId, 'r1');
  });

  testWidgets('a failing start-up does not block the launch', (tester) async {
    final app = App(tester, startup: () async => throw StateError('purge'));
    await app.returning();
    await app.pump();

    expect(app.startups, 1);
    expect(find.byType(ShootScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a slow start-up does not block the launch', (tester) async {
    final app = App(tester, startup: () => Completer<void>().future);
    await app.returning();
    await app.pump();

    expect(find.byType(ShootScreen), findsOneWidget);
  });

  for (final (choice, theme) in [
    (ThemeChoice.light, lightTheme),
    (ThemeChoice.sunlight, sunlightTheme),
    (ThemeChoice.dark, darkTheme),
  ]) {
    testWidgets('the ${choice.name} theme is used and reads well', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final app = App(tester);
      await app.settings.save(AppSettings(theme: choice));
      await app.pump();

      final context = tester.element(find.byType(FirstRunScreen));
      expect(Theme.of(context).colorScheme, theme.colorScheme);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  }

  for (final size in sizes) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('lays out at ${size.width}x${size.height} at $scale', (
        tester,
      ) async {
        final app = App(tester);
        await app.pump(size: size, textScale: scale);
        await app.tapText('ICFRA / NRAA');
        await app.tap(agree);

        expect(tester.takeException(), isNull);
        expect(find.byType(ShootScreen), findsOneWidget);
      });
    }
  }
}
