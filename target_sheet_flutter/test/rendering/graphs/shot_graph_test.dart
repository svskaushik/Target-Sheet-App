import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/rendering/graphs/shot_graph.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:targetsheet_core/core.dart';

import '../target/fixtures.dart';

void main() {
  testWidgets('both graphs paint at 320 px wide and 200% text', (tester) async {
    final f = face('icfra-tr-600y@2024');
    final base = twoAndTen(f);
    final s = base.copyWith(
      shots: [
        for (final shot in base.shots)
          shot.copyWith(windMoa: () => -1, elevMoa: () => 12),
      ],
    );
    for (final shown in [s, series(f, const [])]) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: Column(
                children: [
                  for (final axis in GraphAxis.values)
                    SizedBox(
                      width: 320,
                      height: 200,
                      child: ShotGraph(
                        series: shown,
                        axis: axis,
                        transform: ViewTransform.fit(const Size(320, 200), f),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
    expect(find.byType(ShotGraph), findsNWidgets(2));
  });

  // The keyboard can leave no room for the target, and its zero scale reaches
  // the graphs a frame before they are next resized.
  testWidgets('a target with no scale draws no graph', (tester) async {
    final f = face('icfra-tr-600y@2024');
    for (final axis in GraphAxis.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 140,
              height: 70,
              child: ShotGraph(
                series: twoAndTen(f),
                axis: axis,
                transform: ViewTransform.fit(Size.zero, f),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    }
  });
}
