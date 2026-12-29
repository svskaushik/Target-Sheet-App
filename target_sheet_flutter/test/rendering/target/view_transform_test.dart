import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/rendering/target/view_controller.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:targetsheet_core/core.dart';

import 'fixtures.dart';

const _size = Size(390, 390);
const _sizes = [_size, Size(320, 280), Size(844, 342)];

Rect _frame(ViewTransform t, TargetFace face) => Rect.fromPoints(
  t.toCanvas(ModelPoint(-face.frameWidthMm / 2, face.frameHeightMm / 2)),
  t.toCanvas(ModelPoint(face.frameWidthMm / 2, -face.frameHeightMm / 2)),
);

void main() {
  test('mm to pixels and back is exact to 0.001 mm at every zoom', () {
    for (final face in currentFaces()) {
      for (final size in _sizes) {
        for (var zoom = 1.0; zoom <= 8; zoom += 0.25) {
          final controller = ViewController()
            ..zoomAt(const Offset(40, 70), zoom, size, face)
            ..panBy(const Offset(-23, 17), size, face);
          final t = controller.transform(size, face);
          for (final p in const [
            ModelPoint(0, 0),
            ModelPoint(0.001, -0.001),
            ModelPoint(123.456, 654.321),
            ModelPoint(-1498.5, -889),
          ]) {
            final back = t.fromCanvas(t.toCanvas(p));
            expect(back.xMm, closeTo(p.xMm, 0.001));
            expect(back.yMm, closeTo(p.yMm, 0.001));
          }
        }
      }
    }
  });

  test('model y is up and x is right', () {
    final t = ViewTransform.fit(_size, face('icfra-tr-600y@2024'));
    final centre = t.toCanvas(ModelPoint.zero);
    expect(centre, const Offset(195, 195));
    final p = t.toCanvas(const ModelPoint(100, 100));
    expect(p.dx, greaterThan(centre.dx));
    expect(p.dy, lessThan(centre.dy));
  });

  test('fit view holds the whole frame of every face, centred', () {
    for (final face in currentFaces()) {
      for (final size in _sizes) {
        final frame = _frame(ViewTransform.fit(size, face), face);
        expect(frame.left, greaterThan(0));
        expect(frame.top, greaterThan(0));
        expect(frame.right, lessThan(size.width));
        expect(frame.bottom, lessThan(size.height));
        expect(frame.center.dx, closeTo(size.width / 2, 1e-9));
        expect(frame.center.dy, closeTo(size.height / 2, 1e-9));
      }
    }
  });

  group('ViewController', () {
    final target = face('nrauk-tr-1000y@2025');
    final fit = ViewTransform.fit(_size, target);

    test('zoom stays between 1x and 8x', () {
      final controller = ViewController();
      controller.zoomAt(const Offset(195, 195), 100, _size, target);
      expect(controller.zoom, 8);
      expect(
        controller.transform(_size, target).pxPerMm,
        closeTo(fit.pxPerMm * 8, 1e-9),
      );
      controller.zoomAt(const Offset(195, 195), 0.001, _size, target);
      expect(controller.zoom, 1);
    });

    test('the point under the focal pixel stays there', () {
      final controller = ViewController();
      const focal = Offset(230, 180);
      final before = controller.transform(_size, target).fromCanvas(focal);
      controller.zoomAt(focal, 4, _size, target);
      final after = controller.transform(_size, target).toCanvas(before);
      expect(after.dx, closeTo(focal.dx, 1e-9));
      expect(after.dy, closeTo(focal.dy, 1e-9));
    });

    test('panning moves the target with the finger', () {
      final controller = ViewController()
        ..zoomAt(const Offset(195, 195), 4, _size, target);
      final before = controller.transform(_size, target);
      controller.panBy(const Offset(30, -20), _size, target);
      final moved = controller.transform(_size, target);
      final shift =
          moved.toCanvas(ModelPoint.zero) - before.toCanvas(ModelPoint.zero);
      expect(shift.dx, closeTo(30, 1e-9));
      expect(shift.dy, closeTo(-20, 1e-9));
    });

    test('cannot pan in the fit view', () {
      final controller = ViewController()
        ..panBy(const Offset(500, 500), _size, target);
      expect(controller.transform(_size, target), fit);
    });

    test('the target cannot leave the view', () {
      for (final zoom in [1.5, 2.0, 8.0]) {
        for (final drag in const [Offset(1e5, 1e5), Offset(-1e5, -1e5)]) {
          final controller = ViewController()
            ..zoomAt(const Offset(195, 195), zoom, _size, target)
            ..panBy(drag, _size, target);
          final frame = _frame(controller.transform(_size, target), target);
          final visible = frame.intersect(Offset.zero & _size);
          // At least half of the view in each direction, or all of the frame.
          expect(
            visible.width,
            greaterThanOrEqualTo(frame.width.clamp(0, _size.width / 2) - 1e-6),
          );
          expect(
            visible.height,
            greaterThanOrEqualTo(
              frame.height.clamp(0, _size.height / 2) - 1e-6,
            ),
          );
        }
      }
    });

    test('resizing keeps the zoom and the point in the middle', () {
      final controller = ViewController()
        ..zoomAt(const Offset(230, 180), 4, _size, target);
      final middle = controller
          .transform(_size, target)
          .fromCanvas(_size.center(Offset.zero));
      const turned = Size(342, 342);
      final t = controller.transform(turned, target);
      expect(controller.zoom, 4);
      expect(
        t.fromCanvas(turned.center(Offset.zero)).xMm,
        closeTo(middle.xMm, 1e-6),
      );
      expect(
        t.fromCanvas(turned.center(Offset.zero)).yMm,
        closeTo(middle.yMm, 1e-6),
      );
    });

    test('reset returns to the fit view', () {
      final controller = ViewController()
        ..zoomAt(const Offset(10, 10), 5, _size, target)
        ..reset();
      expect(controller.zoom, 1);
      expect(controller.transform(_size, target), fit);
    });
  });

  test('magnified puts the point in the middle at three times the scale', () {
    final t = ViewTransform.fit(_size, face('dcra-tr-600y@2024'));
    const at = ModelPoint(80, -45);
    final m = t.magnified(at, const Size(128, 128), 3);
    expect(m.pxPerMm, closeTo(t.pxPerMm * 3, 1e-12));
    expect(m.toCanvas(at).dx, closeTo(64, 1e-9));
    expect(m.toCanvas(at).dy, closeTo(64, 1e-9));
  });
}
