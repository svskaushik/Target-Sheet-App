import 'package:flutter/widgets.dart';
import 'package:targetsheet_core/core.dart';

import 'shot_painter.dart';
import 'target_painter.dart';
import 'target_style.dart';
import 'view_transform.dart';

/// The target with its shots, filling the space given. Dragging repaints only
/// the shot layer.
class TargetView extends StatelessWidget {
  const TargetView({
    super.key,
    required this.face,
    required this.series,
    required this.transform,
    this.style = TargetStyle.standard,
    this.crosshair,
  });

  final TargetFace face;
  final Series series;
  final ViewTransform transform;
  final TargetStyle style;
  final ModelPoint? crosshair;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(
          painter: TargetPainter(
            face: face,
            transform: transform,
            style: style,
          ),
        ),
      ),
      RepaintBoundary(
        child: CustomPaint(
          painter: ShotPainter(
            series: series,
            transform: transform,
            style: style,
            crosshair: crosshair,
          ),
        ),
      ),
    ],
  );
}

/// A round 3× view of the spot under the finger, with marks at true size.
class TargetMagnifier extends StatelessWidget {
  const TargetMagnifier({
    super.key,
    required this.face,
    required this.series,
    required this.transform,
    required this.point,
    this.style = TargetStyle.standard,
  });

  static const double diameter = 128;
  static const double magnification = 3;

  final TargetFace face;
  final Series series;

  /// The transform of the target being magnified.
  final ViewTransform transform;

  /// The spot under the finger.
  final ModelPoint point;

  final TargetStyle style;

  @override
  Widget build(BuildContext context) {
    final magnified = transform.magnified(
      point,
      const Size.square(diameter),
      magnification,
    );
    return SizedBox.square(
      dimension: diameter,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: style.ink, width: 2),
        ),
        child: ClipOval(
          child: CustomPaint(
            painter: TargetPainter(
              face: face,
              transform: magnified,
              style: style,
            ),
            foregroundPainter: ShotPainter(
              series: series,
              transform: magnified,
              style: style,
              crosshair: point,
              minDiameter: 0,
            ),
          ),
        ),
      ),
    );
  }
}

/// A small picture of a series: no grid or numbers.
class TargetThumbnail extends StatelessWidget {
  const TargetThumbnail({
    super.key,
    required this.face,
    required this.series,
    required this.size,
    this.style = TargetStyle.standard,
  });

  final TargetFace face;
  final Series series;
  final double size;
  final TargetStyle style;

  @override
  Widget build(BuildContext context) {
    final transform = ViewTransform.fit(Size.square(size), face);
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: TargetPainter(
          face: face,
          transform: transform,
          style: style,
          grid: false,
        ),
        foregroundPainter: ShotPainter(
          series: series,
          transform: transform,
          style: style,
          minDiameter: 3,
          detail: false,
        ),
      ),
    );
  }
}
