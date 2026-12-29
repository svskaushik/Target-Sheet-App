import 'package:flutter/rendering.dart';
import 'package:targetsheet_core/core.dart';

import 'target_style.dart';
import 'view_transform.dart';

/// The frame, aiming mark, 1 MOA grid and rings. No shots.
class TargetPainter extends CustomPainter {
  const TargetPainter({
    required this.face,
    required this.transform,
    required this.style,
    this.grid = true,
  });

  final TargetFace face;
  final ViewTransform transform;
  final TargetStyle style;
  final bool grid;

  @override
  void paint(Canvas canvas, Size size) {
    final halfWidth = face.frameWidthMm / 2;
    final halfHeight = face.frameHeightMm / 2;
    final frame = Rect.fromPoints(
      transform.toCanvas(ModelPoint(-halfWidth, halfHeight)),
      transform.toCanvas(ModelPoint(halfWidth, -halfHeight)),
    );
    final centre = transform.toCanvas(ModelPoint.zero);
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = style.backdrop);

    canvas.save();
    // The long-range 2 ring runs off the top and bottom of the frame.
    canvas.clipRect(frame);
    canvas.drawRect(frame, Paint()..color = style.paper);
    canvas.drawCircle(
      centre,
      face.aimMm / 2 * transform.pxPerMm,
      Paint()..color = style.ink,
    );
    if (grid) _drawGrid(canvas, frame, stroke(style.grid, style.lineWidth / 2));
    for (final zone in face.zones) {
      canvas.drawCircle(
        centre,
        zone.diameterMm / 2 * transform.pxPerMm,
        stroke(
          zone.diameterMm < face.aimMm ? style.lineOnInk : style.ink,
          style.lineWidth,
        ),
      );
    }
    canvas.restore();

    canvas.drawRect(frame, stroke(style.ink, style.lineWidth));
    canvas.restore();
  }

  /// Lines every MOA from the centre.
  void _drawGrid(Canvas canvas, Rect frame, Paint paint) {
    final moa = face.distance.mmPerMoa;
    final columns = face.frameWidthMm / 2 ~/ moa;
    for (var i = -columns; i <= columns; i++) {
      final x = transform.toCanvas(ModelPoint(i * moa, 0)).dx;
      canvas.drawLine(Offset(x, frame.top), Offset(x, frame.bottom), paint);
    }
    final rows = face.frameHeightMm / 2 ~/ moa;
    for (var i = -rows; i <= rows; i++) {
      final y = transform.toCanvas(ModelPoint(0, i * moa)).dy;
      canvas.drawLine(Offset(frame.left, y), Offset(frame.right, y), paint);
    }
  }

  @override
  bool shouldRepaint(TargetPainter old) =>
      old.face != face ||
      old.transform != transform ||
      old.style != style ||
      old.grid != grid;
}
