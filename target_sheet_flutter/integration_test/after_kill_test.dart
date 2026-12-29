/// Second half: the killed series is there unchanged; resume, convert and
/// finish it. Run by `test_driver/m2.dart` after `before_kill_test.dart`.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:target_sheet/main.dart' as app;
import 'package:target_sheet/state/providers.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('resume, convert and finish', (tester) async {
    app.main();
    final file = await appFile('before_kill.json');
    final expected = jsonDecode(file.readAsStringSync()) as Map;

    await waitFor(tester, find.text('Resume'));
    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('0.0 · 0 of 10'), findsOneWidget);
    await tapText(tester, 'Resume');
    await waitFor(tester, target);
    expect(snapshot(openSeries(tester)), expected);

    await tapText(tester, 'A+B');
    expect(openSeries(tester).conversion, Conversion.both);
    expect(find.text('9.1 · 2 of 10'), findsOneWidget);

    for (final point in const [
      ModelPoint(0, 0), // V
      ModelPoint(110, 0), // 5
      ModelPoint(-110, 0), // 5
      ModelPoint(220, 0), // 4
      ModelPoint(0, 380), // 3
      ModelPoint(0, 0), // V
      ModelPoint(0, 110), // 5
      ModelPoint(0, -220), // 4
    ]) {
      await shoot(tester, point);
    }
    expect(find.text('45.3 · 10 of 10'), findsOneWidget);
    expect(
      [for (final s in openSeries(tester).shots) s.computedZone],
      ['V', '5', 'V', '5', '5', '4', '3', 'V', '5', '4'],
    );
    final id = openSeries(tester).id;

    await tapText(tester, 'Done');
    await tap(tester, find.widgetWithText(FilledButton, 'Finish'));
    await waitFor(tester, find.text('Today: 1 series · 45.3'));
    expect(find.text('In progress'), findsNothing);
    expect(find.text('Resume'), findsNothing);

    // What the database holds, not what the screen remembers.
    final repository = containerOf(tester).read(seriesRepositoryProvider);
    final stored = await repository.byId(id);
    expect(stored!.status, SeriesStatus.finished);
    expect(stored.conversion, Conversion.both);
    expect(stored.shots, hasLength(10));
    expect(totalOf(stored), (points: 45, v: 3, fired: 10));
    expect(await repository.watchInProgress().first, isNull);
    final kept = snapshot(stored)['shots']! as List;
    expect(kept.take(2), expected['shots']);
    for (final shot in stored.shots.skip(2)) {
      expect([shot.elevMoa, shot.windMoa], [1.0, -0.5]);
    }
  });
}
