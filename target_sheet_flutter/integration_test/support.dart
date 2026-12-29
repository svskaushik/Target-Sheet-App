/// Helpers shared by the on-device tests. They drive the real app and database;
/// `test_driver/m2.dart` runs them and talks to them through logcat and files.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:target_sheet/main.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:target_sheet/state/session.dart';
import 'package:targetsheet_core/core.dart';

/// Real time, since the database and the platform run for real.
Future<void> waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('Never appeared: $finder');
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await waitFor(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) =>
    tap(tester, find.text(text));

Finder inKey(String key, Finder finder) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: finder);

/// Presses [icon] on the stepper with [key] that many times.
Future<void> step(
  WidgetTester tester,
  String key,
  IconData icon,
  int times,
) async {
  for (var i = 0; i < times; i++) {
    await tap(tester, inKey(key, find.byIcon(icon)));
  }
}

final target = find.byKey(const ValueKey('target'));

/// Where the model point is on the screen, in the fit view.
Offset onTarget(WidgetTester tester, ModelPoint point) =>
    tester.getTopLeft(target) +
    ViewTransform.fit(
      tester.getSize(target),
      faceById('icfra-tr-600y@2024')!,
    ).toCanvas(point);

Future<void> shoot(WidgetTester tester, ModelPoint point) async {
  await tester.tapAt(onTarget(tester, point));
  await tester.pumpAndSettle();
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(TargetSheetApp)));

Series openSeries(WidgetTester tester) =>
    containerOf(tester).read(seriesSessionProvider).value!;

/// Everything about a series that a kill must not change.
Map<String, Object?> snapshot(Series s) => {
  'id': s.id,
  'status': s.status.name,
  'mode': s.entryMode.name,
  'faceId': s.faceId,
  'counting': s.countingShots,
  'sighters': s.convertibleSighters,
  'conversion': s.conversion?.name,
  'rifleId': s.rifleId,
  'gaugeMm': s.gaugeMm,
  'elev': s.currentElevMoa,
  'wind': s.currentWindMoa,
  'shots': [
    for (final shot in s.shots)
      {
        'id': shot.id,
        'seq': shot.seq,
        'kind': shot.kind.name,
        'x': shot.xMm,
        'y': shot.yMm,
        'computed': shot.computedZone,
        'signalled': shot.signalledZone,
        'elev': shot.elevMoa,
        'wind': shot.windMoa,
        'call': shot.call?.name,
      },
  ],
};

/// A file in the app's private storage, which survives the process.
Future<File> appFile(String name) async =>
    File('${(await getApplicationSupportDirectory()).path}/$name');

/// Asks the host for a screenshot, and waits until it has been taken.
Future<void> screenshot(WidgetTester tester, String name) async {
  // Long enough for ripples and the test's touch marks to fade.
  for (var i = 0; i < 15; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final ack = await appFile('ack_$name');
  debugPrint('L10SHOT $name');
  for (var i = 0; i < 300; i++) {
    if (ack.existsSync()) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('No screenshot taken of $name');
}
