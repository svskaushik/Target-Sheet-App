import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

void main() {
  group('stepByClicks', () {
    test('one click each way', () {
      expect(stepByClicks(11, 1, 4), 11.25);
      expect(stepByClicks(11, -1, 8), 10.875);
    });

    test('not set counts from 0', () {
      expect(stepByClicks(null, 1, 4), 0.25);
      expect(stepByClicks(null, -1, 4), -0.25);
    });
  });

  group('nudged', () {
    // 1 MOA at 600 yd (02 section 6.2).
    const distance = Distance(600, DistanceUnit.yd);
    const moa = 159.59291;

    test('0.1 MOA right and up', () {
      final p = nudged(const ModelPoint(10, 20), distance, right: 1, up: 2);
      expect(p.xMm, closeTo(10 + moa / 10, 1e-4));
      expect(p.yMm, closeTo(20 + moa / 5, 1e-4));
    });

    test('left and down are negative', () {
      final p = nudged(ModelPoint.zero, distance, right: -1, up: -1);
      expect(p.xMm, closeTo(-moa / 10, 1e-4));
      expect(p.yMm, closeTo(-moa / 10, 1e-4));
    });
  });
}
