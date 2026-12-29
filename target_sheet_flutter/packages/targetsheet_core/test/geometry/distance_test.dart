import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

void main() {
  test('metres: 1 yd is exactly 0.9144 m', () {
    expect(const Distance(600, DistanceUnit.yd).metres, closeTo(548.64, 1e-9));
    expect(const Distance(600, DistanceUnit.m).metres, 600);
  });

  // docs/spec/02-domain-rules.md section 1.
  const table = [
    (300, DistanceUnit.yd, 79.7965),
    (300, DistanceUnit.m, 87.2665),
    (500, DistanceUnit.yd, 132.9941),
    (600, DistanceUnit.yd, 159.5929),
    (600, DistanceUnit.m, 174.5329),
    (800, DistanceUnit.yd, 212.7905),
    (900, DistanceUnit.m, 261.7994),
    (1000, DistanceUnit.yd, 265.9882),
  ];
  for (final (value, unit, mm) in table) {
    test('mmPerMoa at $value ${unit.name}', () {
      expect(Distance(value, unit).mmPerMoa, closeTo(mm, 0.0001));
    });
  }

  test('value equality', () {
    expect(
      const Distance(600, DistanceUnit.yd),
      Distance(int.parse('600'), DistanceUnit.yd),
    );
    expect(
      const Distance(600, DistanceUnit.yd),
      isNot(const Distance(600, DistanceUnit.m)),
    );
  });
}
