import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/ui/choice_row.dart';
import 'package:target_sheet/ui/empty_state.dart';
import 'package:target_sheet/ui/score_text.dart';
import 'package:target_sheet/ui/status_banner.dart';

import 'harness.dart';

void main() {
  const values = ['V', '5', '4', '3', '2', '1', 'M'];

  testWidgets('choice row reports taps and marks the selection', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final picked = <String>[];
    await pumpUi(
      tester,
      ChoiceRow<String>(
        choices: const [
          Choice('good', '✓', semanticLabel: 'Good'),
          Choice('high', '↑', semanticLabel: 'High'),
        ],
        selected: 'good',
        onSelected: picked.add,
      ),
    );
    await tester.tap(find.text('↑'));
    await tester.tap(find.text('✓'));
    expect(picked, ['high', 'good']);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Good')),
      isSemantics(isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('High')),
      isSemantics(isButton: true, isSelected: false),
    );
    semantics.dispose();
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('all seven values work on a small phone at ${scale}x', (
      tester,
    ) async {
      final picked = <String>[];
      await pumpUi(
        tester,
        ChoiceRow<String>(
          choices: [for (final v in values) Choice(v, v)],
          selected: null,
          onSelected: picked.add,
        ),
        textScale: scale,
      );
      for (final v in values) {
        await tester.tap(find.text(v));
      }
      expect(picked, values);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('status banner runs its action at 200% text', (tester) async {
    var retries = 0;
    await pumpUi(
      tester,
      StatusBanner(
        message: 'Not saved. Storage may be full.',
        actionLabel: 'Try again',
        onAction: () => retries++,
      ),
      textScale: 2,
    );
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('status banner can have no action', (tester) async {
    await pumpUi(tester, const StatusBanner(message: 'Saving'));
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('empty state shows its text and actions at 200%', (tester) async {
    var taps = 0;
    await pumpUi(
      tester,
      EmptyState(
        message: 'Your shoots will appear here.',
        actions: [
          FilledButton(
            onPressed: () => taps++,
            child: const Text('New series'),
          ),
        ],
      ),
      textScale: 2,
    );
    expect(find.text('Your shoots will appear here.'), findsOneWidget);
    await tester.tap(find.text('New series'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('score text writes points, Vs and shots counted', (tester) async {
    await pumpUi(
      tester,
      const Column(
        children: [
          ScoreText(points: 50, v: 7),
          ScoreText(points: 19, v: 1, fired: 4, of: 10),
        ],
      ),
    );
    expect(find.text('50.7'), findsOneWidget);
    expect(find.text('19.1 · 4 of 10'), findsOneWidget);
  });
}
