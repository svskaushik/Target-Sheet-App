import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/ui/value_stepper.dart';

import 'harness.dart';

void main() {
  late int up, down;
  late List<String> typed;

  setUp(() {
    up = 0;
    down = 0;
    typed = [];
  });

  Widget stepper({String? text = '11'}) => ValueStepper(
    label: 'Elev',
    text: text,
    onDecrement: () => down++,
    onIncrement: () => up++,
    onSubmitted: typed.add,
  );

  final plus = find.byIcon(Icons.add);
  final minus = find.byIcon(Icons.remove);

  testWidgets('a tap steps once', (tester) async {
    await pumpUi(tester, stepper());
    await tester.tap(plus);
    await tester.tap(minus);
    await tester.pump(const Duration(seconds: 1));
    expect((up, down), (1, 1));
  });

  testWidgets('holding repeats until the finger lifts', (tester) async {
    await pumpUi(tester, stepper());
    final gesture = await tester.startGesture(tester.getCenter(plus));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(up, greaterThan(5));
    await gesture.up();
    final count = up;
    await tester.pump(const Duration(seconds: 1));
    expect(up, count);
  });

  testWidgets('a cancelled hold stops repeating', (tester) async {
    await pumpUi(tester, stepper());
    final gesture = await tester.startGesture(tester.getCenter(minus));
    await tester.pump(const Duration(seconds: 1));
    await gesture.cancel();
    final count = down;
    await tester.pump(const Duration(seconds: 1));
    expect(down, count);
  });

  testWidgets('an unset value shows a dash', (tester) async {
    await pumpUi(tester, stepper(text: null));
    expect(find.text('–'), findsOneWidget);
  });

  testWidgets('tapping the value lets it be typed', (tester) async {
    await pumpUi(tester, stepper());
    await tester.tap(find.text('11'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), ' 12.25 ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(typed, ['12.25']);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('tapping elsewhere saves what was typed', (tester) async {
    await pumpUi(tester, stepper());
    await tester.tap(find.text('11'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '9');
    await tester.tapAt(const Offset(160, 500));
    await tester.pump();
    expect(typed, ['9']);
  });

  testWidgets('unchanged or empty text is not submitted', (tester) async {
    await pumpUi(tester, stepper());
    for (final entry in ['11', '']) {
      await tester.tap(find.text('11'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), entry);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
    }
    expect(typed, isEmpty);
  });

  testWidgets('buttons are 56 dp and work at 200% text', (tester) async {
    await pumpUi(tester, stepper(text: '2.5L'), textScale: 2);
    expect(tester.takeException(), isNull);
    for (final icon in [plus, minus]) {
      final button = find.ancestor(of: icon, matching: find.byType(IconButton));
      expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(56));
      await tester.tap(icon);
    }
    await tester.tap(find.text('2.5L'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect((up, down), (1, 1));
  });

  testWidgets('screen reader names the value and buttons', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpUi(tester, stepper());
    expect(find.bySemanticsLabel('Elev 11'), findsOneWidget);
    expect(find.bySemanticsLabel('Increase Elev'), findsOneWidget);
    expect(find.bySemanticsLabel('Decrease Elev'), findsOneWidget);
    semantics.dispose();
  });
}
