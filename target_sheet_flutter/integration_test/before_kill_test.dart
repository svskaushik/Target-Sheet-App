/// First half: from a fresh install, start a series, log both sighters, then
/// wait for the host to kill the process. Run by `test_driver/m2.dart`.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:target_sheet/main.dart' as app;
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('start and log, then be killed', (tester) async {
    app.main();
    await tapText(tester, 'ICFRA / NRAA');
    await tapText(tester, 'I understand');
    await tapText(tester, 'New series');
    await tapText(tester, '600y');
    await tap(tester, find.widgetWithText(FilledButton, 'Start'));
    await waitFor(tester, target);

    await step(tester, 'elev-null', Icons.add, 3);
    await step(tester, 'wind-null', Icons.remove, 2);
    await shoot(tester, const ModelPoint(0, 0));
    await step(tester, 'elev-null', Icons.add, 1);
    await shoot(tester, const ModelPoint(0, -110));
    await tap(tester, inKey('calls', find.text('↑')));
    // Signalled lower than plotted.
    await tap(tester, inKey('values', find.text('4')));

    final series = openSeries(tester);
    expect(series.faceId, 'icfra-tr-600y@2024');
    expect(series.status, SeriesStatus.inProgress);
    expect(series.conversion, isNull);
    final [a, b] = series.shots;
    expect(
      [a.kind, a.computedZone, a.signalledZone, a.elevMoa, a.windMoa],
      [ShotKind.sighter, 'V', null, 0.75, -0.5],
    );
    expect(
      [b.kind, b.computedZone, b.signalledZone, b.elevMoa, b.windMoa, b.call],
      [ShotKind.sighter, '5', '4', 1.0, -0.5, ShotCall.high],
    );

    final expected = await appFile('before_kill.json');
    expected.writeAsStringSync(jsonEncode(snapshot(series)), flush: true);
    // Nothing is closed or flushed from here on: the host force-stops the app.
    debugPrint('L10KILL');
    await Future<void>.delayed(const Duration(minutes: 5));
    fail('The process was not killed');
  });
}
