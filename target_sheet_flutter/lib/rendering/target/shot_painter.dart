import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:targetsheet_core/core.dart';

import 'shot_marks.dart';
import 'target_style.dart';
import 'view_transform.dart';

/// The shot marks and, while a shot is being placed, the crosshair.
class ShotPainter extends CustomPainter {
  const ShotPainter({
    required this.series,
    required this.transform,
    required this.style,
    this.crosshair,
    this.minDiameter = 14,
    this.detail = true,
  });

  final Series series;
  final ViewTransform transform;
  final TargetStyle style;

  /// Where the shot being placed is.
  final ModelPoint? crosshair;

  final double minDiameter;

  /// Numbers and rings. Off for the thumbnail.
  final bool detail;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final mark in shotMarks(series, transform, minDiameter: minDiameter)) {
      _drawMark(canvas, mark);
    }
    final at = crosshair;
    if (at != null) _drawCrosshair(canvas, transform.toCanvas(at));
    canvas.restore();
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  void _drawMark(Canvas canvas, ShotMark mark) {
    final radius = mark.diameter / 2;
    final fill = Paint()..color = mark.square ? style.sighter : style.shot;
    // The pale edge separates the mark from the black aiming mark.
    final edge = _stroke(style.onMark, 1);
    if (mark.square) {
      final box = Rect.fromCircle(center: mark.centre, radius: radius);
      canvas.drawRect(box, fill);
      canvas.drawRect(box, edge);
    } else {
      canvas.drawCircle(mark.centre, radius, fill);
      canvas.drawCircle(mark.centre, radius, edge);
    }

    // Outside a square's corners.
    final ring = radius * (mark.square ? math.sqrt2 : 1) + 2;
    if (detail && mark.latest) {
      canvas.drawCircle(mark.centre, ring, _stroke(style.accent, 2.5));
    }
    if (detail && mark.excluded) {
      // Dashed, so that it differs from the latest ring by more than colour.
      final box = Rect.fromCircle(
        center: mark.centre,
        radius: ring + (mark.latest ? 3.5 : 0),
      );
      for (var i = 0; i < 8; i++) {
        final start = i * math.pi / 4;
        canvas.drawArc(
          box,
          start,
          math.pi / 8,
          false,
          _stroke(style.onMark, 4),
        );
        canvas.drawArc(box, start, math.pi / 8, false, _stroke(style.ink, 2));
      }
    }

    if (!detail) return;
    final text = TextPainter(
      text: TextSpan(
        text: mark.label,
        style: TextStyle(
          color: style.onMark,
          fontSize: mark.diameter * 0.6,
          fontWeight: FontWeight.bold,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, mark.centre - text.size.center(Offset.zero));
    text.dispose();
  }

  void _drawCrosshair(Canvas canvas, Offset at) {
    // The bullet's true edge, so that line breaks can be judged.
    final bullet = series.gaugeMm / 2 * transform.pxPerMm;
    for (final paint in [_stroke(style.ink, 3.5), _stroke(style.accent, 1.5)]) {
      canvas.drawCircle(at, bullet, paint);
      for (final arm in const [
        Offset(1, 0),
        Offset(-1, 0),
        Offset(0, 1),
        Offset(0, -1),
      ]) {
        canvas.drawLine(at + arm * 4, at + arm * 18, paint);
      }
    }
  }

  @override
  bool shouldRepaint(ShotPainter old) =>
      old.series != series ||
      old.transform != transform ||
      old.style != style ||
      old.crosshair != crosshair ||
      old.minDiameter != minDiameter ||
      old.detail != detail;
}
