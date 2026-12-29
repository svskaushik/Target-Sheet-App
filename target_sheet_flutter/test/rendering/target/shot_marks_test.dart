import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/rendering/target/shot_marks.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:targetsheet_core/core.dart';

import 'fixtures.dart';

void main() {
  final target = face('icfra-tr-600y@2024');
  final fit = ViewTransform.fit(const Size(390, 390), target);

  test('a mark is bullet sized, but never under 14 dp', () {
    final s = series(target, [shot('a')]);
    expect(shotMarks(s, fit).single.diameter, 14);
    const close = ViewTransform(pxPerMm: 4, centrePixel: Offset.zero);
    expect(shotMarks(s, close).single.diameter, closeTo(s.gaugeMm * 4, 1e-9));
  });

  test('a minimum of zero gives true size, as in the magnifier', () {
    final s = series(target, [shot('a')]);
    expect(
      shotMarks(s, fit, minDiameter: 0).single.diameter,
      closeTo(s.gaugeMm * fit.pxPerMm, 1e-9),
    );
  });

  test('sighters are squares and counting shots circles', () {
    final shots = [
      shot('a', kind: ShotKind.sighter),
      shot('b', kind: ShotKind.sighter),
      shot('c'),
      shot('d', kind: ShotKind.extraSighter),
    ];
    final marks = shotMarks(series(target, shots), fit);
    expect([for (final m in marks) m.label], ['A', 'B', '1', 'S1']);
    expect([for (final m in marks) m.square], [true, true, false, true]);
  });

  test('a converted sighter and a shot over the limit are circles', () {
    final shots = [
      shot('a', kind: ShotKind.sighter),
      shot('b', kind: ShotKind.sighter),
      shot('c'),
    ];
    final marks = shotMarks(
      series(target, shots, conversion: Conversion.both, countingShots: 2),
      fit,
    );
    expect([for (final m in marks) m.label], ['1', '2', '–']);
    expect(marks.any((m) => m.square), isFalse);
  });

  test('marks excluded shots and the latest shot', () {
    final marks = shotMarks(
      series(target, [shot('a', excluded: true), shot('b')]),
      fit,
    );
    expect([for (final m in marks) m.excluded], [true, false]);
    expect([for (final m in marks) m.latest], [false, true]);
  });

  test('a shot with no position has no mark and keeps its number', () {
    final marks = shotMarks(
      series(target, [shot('a', x: null, y: null), shot('b', x: 100, y: 50)]),
      fit,
    );
    expect(marks.single.label, '2');
    expect(marks.single.centre, fit.toCanvas(const ModelPoint(100, 50)));
  });
}
