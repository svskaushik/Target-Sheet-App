import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'features/shoot/support.dart';

void main() {
  testWidgets('app launches without error', (tester) async {
    await App(tester).pump();
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
