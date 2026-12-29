/// Where everything on a graph goes (docs/spec/02-domain-rules.md section 7).
library;

import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:targetsheet_core/core.dart';

import '../target/view_transform.dart';

const double _gap = 4;

/// A line at a whole MOA. [position] is y on the elevation graph and x on the
/// wind graph. [label] is null where there is no room for it.
typedef GraphGridline = ({double position, double valueMoa, String? label});

typedef GraphMark = ({Offset at, bool joined});

final class GraphLayout {
  const GraphLayout({
    required this.axis,
    required this.size,
    required this.labelSize,
    required this.plot,
    required this.centreMoa,
    required this.gridlines,
    required this.points,
    required this.radius,
    required this.mean,
  });

  final GraphAxis axis;
  final Size size;

  /// Room for the widest label.
  final Size labelSize;

  /// Where the shots are. The labels are outside it.
  final Rect plot;

  final double centreMoa;
  final List<GraphGridline> gridlines;
  final List<GraphMark> points;
  final double radius;

  /// Mean of the included shots. Null when there are none or it is off view.
  final ({double position, String label})? mean;

  /// The box of the label for a line at [position]. The scale is before the
  /// plot (left or top) and the mean's value after it.
  Rect labelRect(double position, {bool isMean = false}) {
    final Offset centre;
    if (axis == GraphAxis.elevation) {
      centre = Offset(
        isMean ? size.width - labelSize.width / 2 : labelSize.width / 2,
        _inside(position, labelSize.height, size.height),
      );
    } else {
      centre = Offset(
        _inside(position, labelSize.width, size.width),
        isMean ? size.height - labelSize.height / 2 : labelSize.height / 2,
      );
    }
    return Rect.fromCenter(
      center: centre,
      width: labelSize.width,
      height: labelSize.height,
    );
  }

  List<Rect> labelRects() => [
    for (final line in gridlines)
      if (line.label != null) labelRect(line.position),
    if (mean case final m?) labelRect(m.position, isMean: true),
  ];

  static double _inside(double position, double extent, double length) =>
      position.clamp(extent / 2, math.max(extent / 2, length - extent / 2));
}

/// The size of the widest label a graph is likely to show.
Size measureLabel(TextStyle style, TextScaler scaler) {
  final text = TextPainter(
    text: TextSpan(text: '88.88R', style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();
  final size = text.size;
  text.dispose();
  return size;
}

/// Lays out one graph. [transform] is the target's: the elevation graph is as
/// tall as the target and level with it, the wind graph as wide and under it,
/// so that the gridlines of both line up.
GraphLayout layoutGraph({
  required GraphData data,
  required GraphAxis axis,
  required Size size,
  required ViewTransform transform,
  required double mmPerMoa,
  required Size labelSize,
}) {
  final elevation = axis == GraphAxis.elevation;
  final gutter = (elevation ? labelSize.width : labelSize.height) + _gap;
  final plot = elevation
      ? Rect.fromLTRB(gutter, 0, size.width - gutter, size.height)
      : Rect.fromLTRB(0, gutter, size.width, size.height - gutter);
  final pitch = (elevation ? plot.width : plot.height) / data.slots;
  final radius = math.min(4.0, pitch / 2);

  final pxPerMoa = mmPerMoa * transform.pxPerMm;
  final middle = elevation
      ? transform.centrePixel.dy
      : transform.centrePixel.dx;
  final length = elevation ? size.height : size.width;
  // Pixels run the same way as elevation values, and against wind values.
  final sign = graphOffsetMoa(axis, 1, 0);
  var centre = data.centreMoa;
  double position(double value) =>
      middle + graphOffsetMoa(axis, value, centre) * pxPerMoa;

  for (final point in data.points) {
    final at = position(point.valueMoa);
    final over = at - at.clamp(radius, length - radius);
    if (over != 0) {
      centre += sign * over.sign * (over.abs() / pxPerMoa).ceil();
    }
  }

  final spacing = (elevation ? labelSize.height : labelSize.width) + _gap;
  final step = math.max(1, (spacing / pxPerMoa).ceil());
  final extent = spacing - _gap;
  final gridlines = <GraphGridline>[
    for (
      var i = (-middle / pxPerMoa).ceil();
      i <= ((length - middle) / pxPerMoa).floor();
      i++
    )
      () {
        final at = middle + i * pxPerMoa;
        final value = centre + sign * i;
        final room = at >= extent / 2 && at <= length - extent / 2;
        return (
          position: at,
          valueMoa: value,
          label: room && value % step == 0 ? _label(axis, value) : null,
        );
      }(),
  ];

  final mean = data.meanMoa;
  final meanAt = mean == null ? null : position(mean);
  return GraphLayout(
    axis: axis,
    size: size,
    labelSize: labelSize,
    plot: plot,
    centreMoa: centre,
    gridlines: gridlines,
    points: [
      for (final point in data.points)
        (
          at: elevation
              ? Offset(
                  plot.left + (point.slot + 0.5) * pitch,
                  position(point.valueMoa),
                )
              : Offset(
                  position(point.valueMoa),
                  plot.top + (point.slot + 0.5) * pitch,
                ),
          joined: point.joined,
        ),
    ],
    radius: radius,
    mean: meanAt == null || meanAt < 0 || meanAt > length
        ? null
        : (position: meanAt, label: _label(axis, mean!)),
  );
}

/// Elevation as the scale value; wind as R or L, never signed.
String _label(GraphAxis axis, double value) {
  var text = value.abs().toStringAsFixed(2);
  text = text.replaceFirst(RegExp(r'\.?0+$'), '');
  if (text == '0') return text;
  if (axis == GraphAxis.wind) return '$text${value > 0 ? 'R' : 'L'}';
  return value < 0 ? '-$text' : text;
}
