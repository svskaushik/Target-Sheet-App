import 'package:flutter/widgets.dart';
import 'package:targetsheet_core/core.dart';

import '../target/target_style.dart';
import '../target/view_transform.dart';
import 'graph_layout.dart';

/// The elevation graph (beside the target) or the wind graph (below it).
/// [transform] is the target's, so that one MOA is the same size on both.
class ShotGraph extends StatelessWidget {
  const ShotGraph({
    super.key,
    required this.series,
    required this.axis,
    required this.transform,
    this.style = TargetStyle.standard,
  });

  final Series series;
  final GraphAxis axis;
  final ViewTransform transform;
  final TargetStyle style;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size.infinite,
      painter: _GraphPainter(
        series: series,
        axis: axis,
        transform: transform,
        style: style,
        textScaler: MediaQuery.textScalerOf(context),
      ),
    ),
  );
}

class _GraphPainter extends CustomPainter {
  const _GraphPainter({
    required this.series,
    required this.axis,
    required this.transform,
    required this.style,
    required this.textScaler,
  });

  final Series series;
  final GraphAxis axis;
  final ViewTransform transform;
  final TargetStyle style;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    // An open keyboard can squeeze a graph, or the target it takes its scale
    // from, to nothing. There is then nothing to lay out.
    if (size.shortestSide < 8 || transform.pxPerMm <= 0) return;
    final textStyle = TextStyle(
      color: style.ink,
      fontSize: 11,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final layout = layoutGraph(
      data: graphData(series, axis),
      axis: axis,
      size: size,
      transform: transform,
      mmPerMoa: Distance(series.distanceValue, series.distanceUnit).mmPerMoa,
      labelSize: measureLabel(textStyle, textScaler),
    );
    final plot = layout.plot;
    final elevation = axis == GraphAxis.elevation;
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    (Offset, Offset) across(double position) => elevation
        ? (Offset(plot.left, position), Offset(plot.right, position))
        : (Offset(position, plot.top), Offset(position, plot.bottom));
    void label(String value, Rect box) {
      final text = TextPainter(
        text: TextSpan(text: value, style: textStyle),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout();
      text.paint(canvas, box.center - text.size.center(Offset.zero));
      text.dispose();
    }

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = style.paper);

    for (final line in layout.gridlines) {
      final (from, to) = across(line.position);
      canvas.drawLine(from, to, stroke(style.grid, style.lineWidth / 2));
      if (line.label case final value?) {
        label(value, layout.labelRect(line.position));
      }
    }

    if (layout.mean case final mean?) {
      final (from, to) = across(mean.position);
      final length = (to - from).distance;
      final unit = (to - from) / length;
      for (var d = 0.0; d < length; d += 10) {
        canvas.drawLine(
          from + unit * d,
          from + unit * (d + 6 > length ? length : d + 6),
          stroke(style.ink, style.lineWidth + 0.5),
        );
      }
      label(mean.label, layout.labelRect(mean.position, isMean: true));
    }

    final joined = [
      for (final point in layout.points)
        if (point.joined) point.at,
    ];
    for (var i = 1; i < joined.length; i++) {
      canvas.drawLine(joined[i - 1], joined[i], stroke(style.shot, 1.5));
    }
    for (final point in layout.points) {
      canvas.drawCircle(
        point.at,
        layout.radius,
        point.joined ? (Paint()..color = style.shot) : stroke(style.shot, 1.5),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GraphPainter old) =>
      old.series != series ||
      old.axis != axis ||
      old.transform != transform ||
      old.style != style ||
      old.textScaler != textScaler;
}
