// The whole app: what one screen saves, the next one uses.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/features/book/detail/series_page.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:targetsheet_core/core.dart';

import '../shoot/support.dart';
import 'shell_test.dart' show back, bookRow, tab, tablet;

final target = find.byKey(const ValueKey('target'));
final start = find.widgetWithText(FilledButton, 'Start');

Finder inKey(String key, Finder finder) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: finder);

void main() {
  for (final size in [phone, tablet]) {
    testWidgets('${size.width}: shoot, save the elevation, start again, '
        'correct the first', (tester) async {
      final app = App(tester);
      await app.returning();
      await app.pump(size: size);

      await app.tapText('New series');
      await app.tapText('600y');
      await app.tapText('0');
      await app.tap(start);

      for (var i = 0; i < 4; i++) {
        await app.tap(inKey('elev-null', find.byIcon(Icons.add)));
      }
      await app.tap(inKey('wind-null', find.byIcon(Icons.add)));
      await app.tap(inKey('wind-null', find.byIcon(Icons.remove)));
      // Both 1 MOA low at 600 yards, so 1 more is wanted.
      final face = faceById('icfra-tr-600y@2024')!;
      for (final x in [-50.0, 50.0]) {
        await tester.tapAt(
          tester.getTopLeft(target) +
              ViewTransform.fit(
                tester.getSize(target),
                face,
              ).toCanvas(ModelPoint(x, -159.6)),
        );
        await app.settle();
      }
      await app.tapText('Done');
      await app.tapText('Save');
      expect(find.text('Saved 2 as your 600y elevation.'), findsOneWidget);
      await app.tapText('Finish');
      final first = (await app.finished()).single;

      await app.tapText('New series');
      await app.tapText('600y\nel 2');
      await app.tap(start);
      final second = (await app.inProgress())!;
      expect(second.currentElevMoa, 2);
      expect(second.id, isNot(first.id));
      await back(app);

      await tab(app, 'Book');
      await app.tap(bookRow(first.id));
      await app.tapText('Edit');
      await app.tap(find.byKey(const ValueKey('shot-0')));
      await app.tap(inKey('values', find.text('3')));
      await back(app);

      expect(find.byType(SeriesPage), findsOneWidget);
      final corrected = (await app.finished()).single;
      expect(corrected.id, first.id);
      expect(corrected.shots.first.signalledZone, '3');
      expect(corrected.shots, hasLength(2));
      expect((await app.inProgress())!.id, second.id);
    });
  }
}
