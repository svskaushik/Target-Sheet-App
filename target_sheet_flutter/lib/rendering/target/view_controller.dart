import 'package:flutter/painting.dart';
import 'package:targetsheet_core/core.dart';

import 'view_transform.dart';

const double minZoom = 1;
const double maxZoom = 8;

/// Zoom and pan of the target. The view is held as the model point in the
/// middle, so it survives rotating and resizing.
class ViewController {
  double _zoom = minZoom;
  ModelPoint _middle = ModelPoint.zero;

  double get zoom => _zoom;

  ViewTransform transform(Size size, TargetFace face) {
    final fit = ViewTransform.fit(size, face);
    final middle = _clamp(_middle, size, face);
    return ViewTransform(
      pxPerMm: fit.pxPerMm,
      centrePixel: fit.centrePixel,
    ).magnified(middle, size, _zoom);
  }

  /// Zooms by [factor], keeping the point under [focal] where it is.
  void zoomAt(Offset focal, double factor, Size size, TargetFace face) {
    final held = transform(size, face).fromCanvas(focal);
    _zoom = (_zoom * factor).clamp(minZoom, maxZoom);
    final centred = ViewTransform.fit(
      size,
      face,
    ).magnified(ModelPoint.zero, size, _zoom);
    _middle = _clamp(held - centred.fromCanvas(focal), size, face);
  }

  /// Moves the target by [delta] pixels.
  void panBy(Offset delta, Size size, TargetFace face) {
    final middle = transform(
      size,
      face,
    ).fromCanvas(size.center(Offset.zero) - delta);
    _middle = _clamp(middle, size, face);
  }

  void reset() {
    _zoom = minZoom;
    _middle = ModelPoint.zero;
  }

  /// The view may reach the margin beyond the frame's edge, and no further.
  ModelPoint _clamp(ModelPoint middle, Size size, TargetFace face) {
    final pxPerMm = ViewTransform.fit(size, face).pxPerMm * _zoom;
    double limit(double frameMm, double side) {
      final mm = frameMm / 2 - side * (0.5 - fitMargin) / pxPerMm;
      // Rounding leaves a trace of slack on the side that limits the fit.
      return mm > 1e-6 ? mm : 0;
    }

    final x = limit(face.frameWidthMm, size.width);
    final y = limit(face.frameHeightMm, size.height);
    return ModelPoint(middle.xMm.clamp(-x, x), middle.yMm.clamp(-y, y));
  }
}
