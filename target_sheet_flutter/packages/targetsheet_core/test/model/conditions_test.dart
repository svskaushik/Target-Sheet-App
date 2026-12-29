import 'dart:convert';

import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

// The example in docs/spec/03-data-model.md section 3.
const example =
    '{"v":1,"windFrom":9,"flag":3,"light":"bright","weather":["warm"],'
    '"mirage":"slowRight","tempC":18.5,"notes":""}';

Conditions parse(String s) =>
    Conditions.fromJson(jsonDecode(s) as Map<String, Object?>);

void main() {
  test('reads the spec example', () {
    final c = parse(example);
    expect(c.v, 1);
    expect(c.windFrom, 9);
    expect(c.flag, 3);
    expect(c.light, Light.bright);
    expect(c.weather, [Weather.warm]);
    expect(c.mirage, Mirage.slowRight);
    expect(c.tempC, 18.5);
    expect(c.notes, '');
    expect(c.toJson(), jsonDecode(example));
  });

  test('every field is optional', () {
    expect(Conditions().toJson(), {'v': 1});
    expect(parse('{}'), Conditions());
  });

  test('unknown fields are kept', () {
    const source = '{"v":1,"flag":2,"later":{"a":[1,2]}}';
    final c = parse(source);
    expect(c.copyWith(flag: () => 4).toJson(), {
      'v': 1,
      'flag': 4,
      'later': {
        'a': [1, 2],
      },
    });
    expect(c, parse(source));
    expect(c.hashCode, parse(source).hashCode);
    expect(c, isNot(parse('{"v":1,"flag":2,"later":{"a":[1,3]}}')));
  });

  test('copyWith clears every nullable field', () {
    final c = parse(example).copyWith(
      windFrom: () => null,
      flag: () => null,
      light: () => null,
      weather: [],
      mirage: () => null,
      tempC: () => null,
      notes: () => null,
    );
    expect(c.toJson(), {'v': 1});
    expect(parse(example).copyWith(), parse(example));
  });
}
