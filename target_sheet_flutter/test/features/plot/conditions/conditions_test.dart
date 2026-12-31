import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:targetsheet_core/core.dart';

import '../support.dart';

const _sheet = ValueKey('conditions-sheet');

void main() {
  late Plot plot;

  Future<void> start(
    WidgetTester tester, {
    Size size = phone,
    double textScale = 1,
  }) async {
    plot = Plot(tester);
    await plot.start();
    await plot.pump(size: size, textScale: textScale);
  }

  Future<void> record(String json) async {
    await plot.real(() => plot.session.updateDetails(conditionsJson: json));
    await plot.settle();
  }

  /// A finished series left in the database, as after an app restart.
  Future<void> earlier(String id, String json, {int day = 1}) => plot.real(
    () => plot.series.saveSeries(
      plot.open.copyWith(
        id: id,
        status: SeriesStatus.finished,
        shotAt: DateTime.utc(2027, 1, day),
        conditionsJson: json,
        shots: [],
      ),
    ),
  );

  Future<void> openSheet() => plot.more('Conditions');
  Future<void> done() => plot.tapText('Done');

  Map<String, Object?> saved() =>
      jsonDecode(plot.open.conditionsJson) as Map<String, Object?>;

  Finder choice(String row, String label) => find.descendant(
    of: find.byKey(ValueKey(row)),
    matching: find.text(label),
  );

  Finder field(String key) => find.byKey(ValueKey(key));

  Future<void> type(String key, String text) async {
    await plot.tester.ensureVisible(field(key));
    await plot.tester.enterText(field(key), text);
    await plot.settle();
  }

  testWidgets('every control records its field', (tester) async {
    await start(tester);
    await openSheet();
    await plot.tap(find.byKey(const ValueKey('wind-9')));
    await plot.tap(choice('flag', '3'));
    await plot.tap(choice('light', 'Bright'));
    await plot.tap(choice('weather', 'Warm'));
    await plot.tap(choice('weather', 'Rain'));
    await plot.tap(choice('mirage', 'Slow right'));
    await type('temperature', '18,5');
    await type('notes', 'Gusty');
    await done();

    expect(find.byKey(_sheet), findsNothing);
    expect(saved(), {
      'v': 1,
      'windFrom': 9,
      'flag': 3,
      'light': 'bright',
      'weather': ['warm', 'rain'],
      'mirage': 'slowRight',
      'tempC': 18.5,
      'notes': 'Gusty',
    });
    await plot.flush();
    expect(
      (await plot.series.byId(plot.open.id))!.conditionsJson,
      plot.open.conditionsJson,
    );
  });

  testWidgets('a second tap clears a choice, and empty text clears a field', (
    tester,
  ) async {
    await start(tester);
    await record(
      '{"v":1,"windFrom":3,"flag":0,"light":"dull","weather":["hot"],'
      '"mirage":"boiling","tempC":-2,"notes":"x"}',
    );
    await openSheet();
    await plot.tap(find.byKey(const ValueKey('wind-3')));
    await plot.tap(choice('flag', '0'));
    await plot.tap(choice('light', 'Dull'));
    await plot.tap(choice('weather', 'Hot'));
    await plot.tap(choice('mirage', 'Boiling'));
    await type('temperature', '');
    await type('notes', '  ');
    await done();
    expect(saved(), {'v': 1});
  });

  testWidgets('unknown fields survive a save', (tester) async {
    await start(tester);
    await record('{"v":1,"flag":3,"future":{"a":1}}');
    await openSheet();
    await plot.tap(choice('flag', '4'));
    await done();
    expect(saved(), {
      'v': 1,
      'flag': 4,
      'future': {'a': 1},
    });
  });

  testWidgets('closing without a change writes nothing', (tester) async {
    await start(tester);
    await record('{"v":1,"tempC":12}');
    final before = plot.open;
    await openSheet();
    await done();
    expect(plot.open, same(before));
  });

  testWidgets('each change is written while the sheet is still open', (
    tester,
  ) async {
    await start(tester);
    Future<Map<String, Object?>> stored() async {
      await plot.flush();
      final series = await plot.series.byId(plot.open.id);
      return jsonDecode(series!.conditionsJson) as Map<String, Object?>;
    }

    await openSheet();
    await plot.tap(choice('flag', '2'));
    expect(await stored(), {'v': 1, 'flag': 2});
    await type('temperature', '7');
    expect(await stored(), {'v': 1, 'flag': 2, 'tempC': 7.0});
    await type('notes', 'gusty');
    expect(await stored(), {'v': 1, 'flag': 2, 'tempC': 7.0, 'notes': 'gusty'});
    expect(find.byKey(_sheet), findsOneWidget);

    await plot.dismiss();
    await plot.tapText('Undo');
    expect(saved(), {'v': 1, 'flag': 2, 'tempC': 7.0});
  });

  testWidgets('values this version does not know are kept', (tester) async {
    await start(tester);
    await record(
      '{"v":1,"light":"dusk","mirage":"swirl","weather":["fog","warm"]}',
    );
    await openSheet();
    expect(tester.takeException(), isNull);
    await plot.tap(choice('flag', '1'));
    await plot.tap(choice('weather', 'Warm'));
    expect(saved(), {
      'v': 1,
      'flag': 1,
      'light': 'dusk',
      'mirage': 'swirl',
      'weather': ['fog'],
    });
    await plot.tap(choice('light', 'Dull'));
    expect(saved()['light'], 'dull');
  });

  testWidgets('a temperature that is not a number is refused', (tester) async {
    await start(tester);
    await openSheet();
    await type('temperature', '1-2');
    expect(find.text('Enter a number'), findsOneWidget);
    await done();
    expect(saved(), {'v': 1});
  });

  testWidgets('the number field takes no stylus handwriting', (tester) async {
    await start(tester);
    await openSheet();
    final temperature = tester.widget<TextField>(field('temperature'));
    expect(temperature.stylusHandwritingEnabled, isFalse);
    expect(
      temperature.keyboardType,
      const TextInputType.numberWithOptions(signed: true, decimal: true),
    );
  });

  group('Same as last series', () {
    ButtonStyleButton button(WidgetTester tester) => tester
        .widget<ButtonStyleButton>(find.byKey(const ValueKey('same-as-last')));

    testWidgets('copies the newest one, keeping unknown fields', (
      tester,
    ) async {
      await start(tester);
      await earlier('old', '{"v":1,"flag":1}');
      await earlier('new', '{"v":1,"flag":5,"tempC":21,"notes":"n"}', day: 2);
      await record('{"v":1,"light":"dull","mine":true}');
      await openSheet();
      await plot.tap(find.byKey(const ValueKey('same-as-last')));
      expect(find.text('21'), findsOneWidget);
      await done();
      expect(saved(), {
        'v': 1,
        'flag': 5,
        'tempC': 21.0,
        'notes': 'n',
        'mine': true,
      });
    });

    testWidgets('is off when there is no earlier series', (tester) async {
      await start(tester);
      await openSheet();
      expect(button(tester).enabled, isFalse);
    });

    testWidgets('is off when the last series recorded nothing', (tester) async {
      await start(tester);
      await earlier('old', '{"v":1,"flag":1}');
      await earlier('new', '{"v":1}', day: 2);
      await openSheet();
      expect(button(tester).enabled, isFalse);
    });
  });

  for (final size in const [
    smallPhone,
    phone,
    Size(844, 390),
    Size(820, 1180),
    Size(1180, 820),
  ]) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('fits $size at $textScale text', (tester) async {
        await start(tester, size: size, textScale: textScale);
        await openSheet();
        expect(tester.takeException(), isNull);
        for (var hour = 1; hour <= 12; hour++) {
          final box = tester.getSize(find.byKey(ValueKey('wind-$hour')));
          expect(box.shortestSide, greaterThanOrEqualTo(48));
        }
        await plot.tap(find.byKey(const ValueKey('wind-6')));
        await type('notes', 'ok');
        await done();
        expect(saved(), {'v': 1, 'windFrom': 6, 'notes': 'ok'});
      });
    }
  }
}
