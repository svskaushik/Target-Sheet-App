import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

void main() {
  group('ModelPoint arithmetic', () {
    test('addition', () {
      const a = ModelPoint(1, 2);
      const b = ModelPoint(3, -1);
      expect(a + b, equals(const ModelPoint(4, 1)));
    });

    test('subtraction', () {
      const a = ModelPoint(5, 3);
      const b = ModelPoint(2, 4);
      expect(a - b, equals(const ModelPoint(3, -1)));
    });

    test('scale', () {
      const p = ModelPoint(4, -2);
      expect(p.scale(0.5), equals(const ModelPoint(2, -1)));
    });

    test('magnitude of (3, 4) is 5', () {
      const p = ModelPoint(3, 4);
      expect(p.magnitude, closeTo(5.0, 1e-9));
    });

    test('distanceTo', () {
      const a = ModelPoint(0, 0);
      const b = ModelPoint(3, 4);
      expect(a.distanceTo(b), closeTo(5.0, 1e-9));
    });
  });
}
