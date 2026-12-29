import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:target_sheet/rendering/graphs/graph_layout.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:targetsheet_core/core.dart';

import '../target/fixtures.dart';

const _size = Size(320, 320);
const _label = Size(20, 12);

final _face = face('icfra-tr-600y@2024');
final _moa = _face.distance.mmPerMoa;

/// A shot [x], [y] MOA from the centre, fired on the given setting.
Shot _at(
  int i,
  double x,
  double y, {
  double wind = 0,
  double elev = 12,
  bool excluded = false,
}) => shot(
  's$i',
  x: x * _moa,
  y: y * _moa,
  excluded: excluded,
).copyWith(windMoa: () => wind, elevMoa: () => elev);

GraphLayout _layout(
  List<Shot> shots,
  GraphAxis axis, {
  Size size = _size,
  Size labelSize = _label,
  ViewTransform? transform,
  TargetFace? on,
}) {
  final f = on ?? _face;
  final s = series(f, shots);
  return layoutGraph(
    data: graphData(s, axis),
    axis: axis,
    size: size,
    transform: transform ?? ViewTransform.fit(size, f),
    mmPerMoa: f.distance.mmPerMoa,
    labelSize: labelSize,
  );
}

void main() {
  group('orientation', () {
    test('a shot 1 MOA high is higher up than a centred shot', () {
      final p = _layout([
        _at(0, 0, 0),
        _at(1, 0, 1),
      ], GraphAxis.elevation).points;

      expect(p[1].at.dy, lessThan(p[0].at.dy));
    });

    test('a shot 1 MOA right is further right than a centred shot', () {
      final p = _layout([_at(0, 0, 0), _at(1, 1, 0)], GraphAxis.wind).points;

      expect(p[1].at.dx, greaterThan(p[0].at.dx));
    });

    test('elevation shots run left to right, wind shots top to bottom', () {
      final shots = [_at(0, 0, 0), _at(1, 0, 0)];
      final elev = _layout(shots, GraphAxis.elevation).points;
      final wind = _layout(shots, GraphAxis.wind).points;

      expect(elev[1].at.dx, greaterThan(elev[0].at.dx));
      expect(wind[1].at.dy, greaterThan(wind[0].at.dy));
    });

    test('larger elevation values are lower, R is left of L', () {
      final elev = _layout([_at(0, 0, 0)], GraphAxis.elevation).gridlines;
      final wind = _layout([_at(0, 0, 0)], GraphAxis.wind).gridlines;
      double pos(List<GraphGridline> g, double v) =>
          g.singleWhere((l) => l.valueMoa == v).position;

      expect(pos(elev, 13), greaterThan(pos(elev, 12)));
      expect(pos(wind, 1), lessThan(pos(wind, -1)));
    });
  });

  test('gridlines line up with the target in the fit view', () {
    for (final f in currentFaces()) {
      final t = ViewTransform.fit(_size, f);
      for (final axis in GraphAxis.values) {
        final layout = _layout([_at(0, 0, 0)], axis, on: f, transform: t);
        expect(layout.gridlines, isNotEmpty);
        for (final line in layout.gridlines) {
          // The target draws a line every MOA from the centre.
          final moa = axis == GraphAxis.elevation
              ? (line.position - t.toCanvas(ModelPoint.zero).dy) /
                    (f.distance.mmPerMoa * t.pxPerMm)
              : (line.position - t.toCanvas(ModelPoint.zero).dx) /
                    (f.distance.mmPerMoa * t.pxPerMm);
          final mm = moa.roundToDouble() * f.distance.mmPerMoa;
          final target = t.toCanvas(ModelPoint(mm, -mm));
          expect(
            line.position,
            closeTo(axis == GraphAxis.elevation ? target.dy : target.dx, 1),
            reason: '${f.id} $axis',
          );
        }
      }
    }
  });

  test('a shot sits level with its hole when the dial is on the centre', () {
    final t = ViewTransform.fit(_size, _face);
    final shots = [_at(0, 0, 0), _at(1, 0.7, 1.3)];
    final hole = t.toCanvas(ModelPoint(0.7 * _moa, 1.3 * _moa));

    expect(
      _layout(shots, GraphAxis.elevation).points[1].at.dy,
      closeTo(hole.dy, 1e-9),
    );
    expect(
      _layout(shots, GraphAxis.wind).points[1].at.dx,
      closeTo(hole.dx, 1e-9),
    );
  });

  group('centre', () {
    test('is the first included shot rounded to a whole MOA', () {
      final layout = _layout([_at(0, 0, 0, elev: 12.25)], GraphAxis.elevation);

      expect(layout.centreMoa, 12);
    });

    test('shifts by whole MOA to keep a new point in view', () {
      for (final axis in GraphAxis.values) {
        for (final sign in [1.0, -1.0]) {
          final shots = [
            _at(0, 0, 0),
            _at(1, 0, 0, wind: sign * 8.25, elev: 12 + sign * 8.25),
          ];
          final layout = _layout(shots, axis);
          final p = layout.points.last.at;
          final along = axis == GraphAxis.elevation ? p.dy : p.dx;

          expect(layout.centreMoa, layout.centreMoa.roundToDouble());
          expect(layout.centreMoa, isNot(axis == GraphAxis.elevation ? 12 : 0));
          expect(along, inInclusiveRange(0, 320), reason: '$axis $sign');
        }
      }
    });
  });

  test('the mean is at its value and labelled without a sign', () {
    final shots = [
      _at(0, 0, 0, wind: -2, elev: 11),
      _at(1, 0, 0, wind: -2.5, elev: 11.25),
    ];
    final wind = _layout(shots, GraphAxis.wind);
    final elev = _layout(shots, GraphAxis.elevation);

    expect(wind.mean!.label, '2.25L');
    expect(elev.mean!.label, '11.13');
    expect(
      wind.mean!.position,
      closeTo((wind.points[0].at.dx + wind.points[1].at.dx) / 2, 1e-9),
    );
  });

  test('excluded shots are not joined', () {
    final layout = _layout([
      _at(0, 0, 0),
      _at(1, 1, 1, excluded: true),
    ], GraphAxis.wind);

    expect([for (final p in layout.points) p.joined], [true, false]);
  });

  test('wind labels read R, 0, L and elevation labels are scale values', () {
    List<String> labels(GraphAxis axis) => [
      for (final l in _layout([_at(0, 0, 0)], axis).gridlines) ?l.label,
    ];

    expect(labels(GraphAxis.wind), containsAllInOrder(['1R', '0', '1L']));
    expect(labels(GraphAxis.elevation), containsAll(['11', '12', '13']));
  });

  test('22 shots fit', () {
    final shots = [for (var i = 0; i < 22; i++) _at(i, 0, 0)];
    for (final axis in GraphAxis.values) {
      final layout = _layout(shots, axis, size: const Size(160, 160));

      expect(layout.points, hasLength(22));
      final along = [
        for (final p in layout.points)
          axis == GraphAxis.elevation ? p.at.dx : p.at.dy,
      ];
      for (var i = 0; i < 22; i++) {
        expect(along[i] - layout.radius, greaterThanOrEqualTo(0));
        expect(along[i] + layout.radius, lessThanOrEqualTo(160));
        if (i > 0) {
          expect(
            along[i] - along[i - 1],
            greaterThanOrEqualTo(2 * layout.radius - 1e-9),
          );
        }
      }
    }
  });

  test('labels never overlap at 320 px wide', () {
    // Twice the usual text size in the square test font.
    const style = TextStyle(fontSize: 22);
    final labelSize = measureLabel(style, TextScaler.noScaling);
    for (final f in currentFaces()) {
      for (final axis in GraphAxis.values) {
        for (final elev in [-3.0, 12.0, 102.25]) {
          final layout = _layout(
            [
              _at(0, 0, 0, elev: elev, wind: -10.25),
              _at(1, 0.1, 0.1, elev: elev, wind: -10.25),
            ],
            axis,
            on: f,
            labelSize: labelSize,
          );
          final rects = layout.labelRects();
          expect(rects.length, greaterThan(1), reason: '${f.id} $axis');
          for (var i = 0; i < rects.length; i++) {
            expect(
              (Offset.zero & _size).expandToInclude(rects[i]),
              Offset.zero & _size,
              reason: '${f.id} $axis inside',
            );
            for (var j = i + 1; j < rects.length; j++) {
              expect(
                rects[i].overlaps(rects[j]),
                isFalse,
                reason: '${f.id} $axis ${rects[i]} ${rects[j]}',
              );
            }
          }
        }
      }
    }
  });
}
