import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:targetsheet_core/core.dart';

/// Room left round the frame in the fit view, as a fraction of each side, so
/// that a shot just off the target can still be touched.
const double fitMargin = 0.05;

/// Maps model mm (origin at the target centre, y up) to pixels (y down).
/// The only place that flips y.
@immutable
final class ViewTransform {
  const ViewTransform({required this.pxPerMm, required this.centrePixel});

  /// The whole frame of [face], centred in [size].
  factory ViewTransform.fit(Size size, TargetFace face) => ViewTransform(
    pxPerMm:
        (1 - 2 * fitMargin) *
        math.min(
          size.width / face.frameWidthMm,
          size.height / face.frameHeightMm,
        ),
    centrePixel: size.center(Offset.zero),
  );

  final double pxPerMm;

  /// Pixel position of the target centre.
  final Offset centrePixel;

  Offset toCanvas(ModelPoint p) => Offset(
    centrePixel.dx + p.xMm * pxPerMm,
    centrePixel.dy - p.yMm * pxPerMm,
  );

  ModelPoint fromCanvas(Offset px) => ModelPoint(
    (px.dx - centrePixel.dx) / pxPerMm,
    (centrePixel.dy - px.dy) / pxPerMm,
  );

  /// [factor] times this scale, with [at] in the middle of [size].
  ViewTransform magnified(ModelPoint at, Size size, double factor) {
    final scaled = ViewTransform(
      pxPerMm: pxPerMm * factor,
      centrePixel: Offset.zero,
    );
    return ViewTransform(
      pxPerMm: scaled.pxPerMm,
      centrePixel: size.center(Offset.zero) - scaled.toCanvas(at),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ViewTransform &&
      other.pxPerMm == pxPerMm &&
      other.centrePixel == centrePixel;

  @override
  int get hashCode => Object.hash(pxPerMm, centrePixel);
}
