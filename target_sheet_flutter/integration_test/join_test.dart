/// Shoot, save the elevation, start again, correct the first, on the real app
/// and database. The same steps as `test/features/shell/join_test.dart`.
/// Run by `test_driver/m2.dart` from a fresh install.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:target_sheet/main.dart' as app;
import 'package:target_sheet/state/providers.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('one screen saves, the next uses it', (tester) async {
    final start = find.widgetWithText(FilledButton, 'Start');

    app.main();
    await tapText(tester, 'ICFRA / NRAA');
    await tapText(tester, 'I understand');
    await tapText(tester, 'New series');
    await tapText(tester, '600y');
    await tapText(tester, '0');
    await tap(tester, start);
    await waitFor(tester, target);

    await step(tester, 'elev-null', Icons.add, 4);
    await step(tester, 'wind-null', Icons.add, 1);
    await step(tester, 'wind-null', Icons.remove, 1);
    // Both 1 MOA low at 600 yards, so 1 more is wanted.
    await shoot(tester, const ModelPoint(-50, -159.6));
    await shoot(tester, const ModelPoint(50, -159.6));
    final first = openSeries(tester).id;
    await tapText(tester, 'Done');
    await tapText(tester, 'Save');
    await waitFor(tester, find.text('Saved 2 as your 600y elevation.'));
    await tap(tester, find.text('Finish'));

    await tapText(tester, 'New series');
    await tapText(tester, '600y\nel 2');
    await tap(tester, start);
    await waitFor(tester, target);
    expect(openSeries(tester).currentElevMoa, 2);
    final second = openSeries(tester).id;
    await tap(tester, find.byType(BackButton));

    await tapText(tester, 'Book');
    await tap(tester, find.byKey(ValueKey('series-$first')));
    await tapText(tester, 'Edit');
    await tap(tester, find.byKey(const ValueKey('shot-0')));
    await tap(tester, inKey('values', find.text('3')));
    await tap(tester, find.byType(BackButton));
    await waitFor(tester, find.text('Edit'));

    final repository = containerOf(tester).read(seriesRepositoryProvider);
    final corrected = (await repository.byId(first))!;
    expect(corrected.status, SeriesStatus.finished);
    expect(corrected.shots.first.signalledZone, '3');
    expect(corrected.shots, hasLength(2));
    expect((await repository.watchInProgress().first)!.id, second);
  });
}
