import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('Graphs opens at the top after the controls were scrolled', (
    tester,
  ) async {
    final host = Plot(tester);
    await host.start();
    await host.pump(size: smallPhone, textScale: 2);
    final lower = find.byWidgetPredicate(
      (w) => w is SingleChildScrollView && w.scrollDirection == Axis.vertical,
    );
    ScrollPosition position() => tester
        .state<ScrollableState>(
          find.descendant(of: lower, matching: find.byType(Scrollable)).first,
        )
        .position;
    position().jumpTo(position().maxScrollExtent);
    await host.settle();
    expect(position().pixels, greaterThan(0));

    await tester.tap(find.text('Graphs'));
    await host.settle();

    expect(position().pixels, 0);
  });
}
