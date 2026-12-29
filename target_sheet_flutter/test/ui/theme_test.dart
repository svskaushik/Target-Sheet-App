import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/ui/choice_row.dart';
import 'package:target_sheet/ui/empty_state.dart';
import 'package:target_sheet/ui/score_text.dart';
import 'package:target_sheet/ui/status_banner.dart';
import 'package:target_sheet/ui/theme.dart';
import 'package:target_sheet/ui/value_stepper.dart';

import 'harness.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

Widget gallery() => Column(
  children: [
    const ScoreText(points: 19, v: 1, fired: 4, of: 10),
    ValueStepper(
      label: 'Elev',
      text: '11',
      onDecrement: () {},
      onIncrement: () {},
      onSubmitted: (_) {},
    ),
    ChoiceRow<String>(
      choices: const [Choice('V', 'V'), Choice('5', '5')],
      selected: 'V',
      onSelected: (_) {},
    ),
    StatusBanner(
      message: 'Not saved. Storage may be full.',
      actionLabel: 'Try again',
      onAction: () {},
    ),
    EmptyState(
      message: 'Your shoots will appear here.',
      actions: [
        FilledButton(onPressed: () {}, child: const Text('New series')),
        OutlinedButton(
          onPressed: () {},
          child: const Text('Enter a past shoot'),
        ),
        TextButton(onPressed: () {}, child: const Text('Not now')),
      ],
    ),
  ],
);

void main() {
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    group(name, () {
      final c = theme.colorScheme;

      test('text colours reach 4.5:1', () {
        final pairs = {
          'onSurface': (c.onSurface, c.surface),
          'onSurfaceVariant': (c.onSurfaceVariant, c.surface),
          'onSurface on container': (c.onSurface, c.surfaceContainer),
          'onPrimary': (c.onPrimary, c.primary),
          'primary as text': (c.primary, c.surface),
          'onError': (c.onError, c.error),
          'error as text': (c.error, c.surface),
          'onErrorContainer': (c.onErrorContainer, c.errorContainer),
        };
        for (final MapEntry(:key, value: (fg, bg)) in pairs.entries) {
          expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: key);
        }
      });

      test('a selected row stays readable', () {
        expect(
          contrast(c.onSurface, c.secondaryContainer),
          greaterThanOrEqualTo(7),
        );
      });

      test('score and sight values reach 7:1', () {
        expect(contrast(c.onSurface, c.surface), greaterThanOrEqualTo(7));
      });

      test('figures are tabular', () {
        for (final style in [
          theme.textTheme.bodyMedium,
          theme.textTheme.headlineMedium,
          theme.textTheme.labelLarge,
        ]) {
          expect(
            style!.fontFeatures,
            contains(const FontFeature.tabularFigures()),
          );
        }
      });

      testWidgets('widgets meet the accessibility guidelines', (tester) async {
        final semantics = tester.ensureSemantics();
        // Tall enough that the guidelines see every control.
        const size = Size(320, 1200);
        await pumpUi(tester, gallery(), theme: theme, size: size);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });

      testWidgets('widgets fit at 200% text', (tester) async {
        await pumpUi(tester, gallery(), theme: theme, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    });
  }

  test('sunlight is black on white with no light greys', () {
    final c = sunlightTheme.colorScheme;
    expect(c.surface, const Color(0xFFFFFFFF));
    expect(c.onSurface, const Color(0xFF000000));
    for (final line in [c.onSurfaceVariant, c.outline, c.outlineVariant]) {
      expect(contrast(line, c.surface), greaterThanOrEqualTo(4.5));
    }
  });

  test('sunlight has thicker lines than light', () {
    expect(
      sunlightTheme.dividerTheme.thickness,
      greaterThan(lightTheme.dividerTheme.thickness!),
    );
  });
}
