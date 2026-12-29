import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:targetsheet_core/core.dart';

import '../../rendering/target/target_style.dart';
import '../../rendering/target/target_view.dart';
import '../../rendering/target/view_controller.dart';
import '../../rendering/target/view_transform.dart';

/// How close to the open shot a finger has to land to drag it.
const double _grabRadius = 24;

/// How far a finger may wobble on a shot before it counts as dragging it.
const double _dragSlop = 6;

/// Where iOS starts its swipe back.
const double _iosEdge = 20;

/// The target and the touch handling on it (04 §5.3). It watches raw pointers,
/// so that a second finger is seen at once.
class TargetPad extends StatefulWidget {
  const TargetPad({
    super.key,
    required this.face,
    required this.series,
    required this.openShot,
    required this.openLabel,
    required this.canLog,
    required this.view,
    required this.transform,
    required this.style,
    required this.haptics,
    required this.onLog,
    required this.onMove,
  });

  final TargetFace face;
  final Series series;
  final Shot? openShot;
  final String? openLabel;

  /// False when the series is complete.
  final bool canLog;

  /// Zoom and pan, kept by the screen.
  final ViewController view;

  /// Told the transform in use, for the graphs.
  final ValueNotifier<ViewTransform?> transform;

  final TargetStyle style;
  final bool haptics;
  final ValueChanged<ModelPoint> onLog;
  final void Function(String shotId, ModelPoint to) onMove;

  @override
  State<TargetPad> createState() => _TargetPadState();
}

class _TargetPadState extends State<TargetPad> {
  final _box = GlobalKey();
  final _touches = <int, Offset>{};
  bool _pinching = false;

  /// The pointer placing or dragging a shot, and where that shot now is.
  int? _active;
  ModelPoint? _point;
  Offset _downAt = Offset.zero;
  bool _moved = false;

  /// The shot being set, and its offset from the finger.
  String? _shotId;
  Offset _grab = Offset.zero;

  int? _stylus;
  Timer? _afterStylus;

  /// The pointer last put down on the Fit button.
  int? _onButton;

  String? _message;
  Timer? _messageTimer;

  @override
  void dispose() {
    _afterStylus?.cancel();
    _messageTimer?.cancel();
    super.dispose();
  }

  Size get _size =>
      (_box.currentContext!.findRenderObject()! as RenderBox).size;

  /// Read from the box as it is now, so that it holds after a resize.
  Offset _local(PointerEvent e) =>
      (_box.currentContext!.findRenderObject()! as RenderBox).globalToLocal(
        e.position,
      );

  ViewTransform get _transform => widget.view.transform(_size, widget.face);

  void _say(String message) {
    _messageTimer?.cancel();
    setState(() => _message = message);
    _messageTimer = Timer(const Duration(seconds: 4), () {
      setState(() => _message = null);
    });
  }

  void _down(PointerDownEvent e) {
    final stylus =
        e.kind == PointerDeviceKind.stylus ||
        e.kind == PointerDeviceKind.invertedStylus;
    if (stylus) {
      // Whatever touched before was most likely the hand holding it.
      _cancel();
      _touches.clear();
      _pinching = false;
      _afterStylus?.cancel();
      _afterStylus = null;
      _stylus = e.pointer;
      _begin(e);
      return;
    }
    if (_stylus != null) return;
    _touches[e.pointer] = _local(e);
    if (_touches.length == 1 && !_pinching) {
      if (_afterStylus?.isActive ?? false) return;
      _begin(e);
    } else {
      _pinching = true;
      _cancel();
    }
  }

  void _begin(PointerDownEvent e) {
    // The button has its own job, and the edge is the system's.
    if (e.pointer == _onButton) return;
    if (defaultTargetPlatform == TargetPlatform.iOS &&
        e.position.dx < _iosEdge) {
      return;
    }
    final at = _local(e);
    final open = widget.openShot;
    var grab = Offset.zero;
    if (open != null && open.xMm != null) {
      final shot = _transform.toCanvas(ModelPoint(open.xMm!, open.yMm!));
      if ((shot - at).distance > _grabRadius) {
        _say(
          'Editing shot ${widget.openLabel}. Tap the next shot to carry on.',
        );
        return;
      }
      grab = shot - at;
    } else if (open == null && !widget.canLog) {
      _say('Series complete. Add an extra sighter or tap Done.');
      return;
    }
    setState(() {
      _active = e.pointer;
      _shotId = open?.id;
      _grab = grab;
      _downAt = at;
      _moved = false;
      _point = _transform.fromCanvas(at + grab);
    });
  }

  void _move(PointerMoveEvent e) {
    final at = _local(e);
    if (e.pointer == _active) {
      final dragging = _shotId != null && widget.openShot?.xMm != null;
      final slop = dragging ? _dragSlop : 0;
      if (!_moved && (at - _downAt).distance <= slop) return;
      final size = _size;
      final inside = Offset(
        at.dx.clamp(0, size.width),
        at.dy.clamp(0, size.height),
      );
      setState(() {
        _moved = true;
        _point = _transform.fromCanvas(inside + _grab);
      });
    }
    if (!_touches.containsKey(e.pointer)) return;
    if (_pinching && _touches.length >= 2) {
      final ids = _touches.keys.take(2).toList();
      Offset middle() => (_touches[ids[0]]! + _touches[ids[1]]!) / 2;
      double apart() => (_touches[ids[0]]! - _touches[ids[1]]!).distance;
      final before = middle(), spread = apart();
      _touches[e.pointer] = at;
      final size = _size;
      setState(() {
        widget.view.panBy(middle() - before, size, widget.face);
        if (spread > 0 && apart() > 0) {
          widget.view.zoomAt(middle(), apart() / spread, size, widget.face);
        }
      });
    } else {
      _touches[e.pointer] = at;
    }
  }

  void _up(PointerEvent e, {required bool lifted}) {
    if (e.pointer == _active) {
      if (lifted) _commit();
      _cancel();
    }
    if (e.pointer == _stylus) {
      _stylus = null;
      _afterStylus = Timer(const Duration(milliseconds: 500), () {});
    }
    _touches.remove(e.pointer);
    if (_touches.isEmpty) _pinching = false;
  }

  void _commit() {
    final point = _point!;
    final id = _shotId;
    if (id == null) {
      widget.onLog(point);
    } else {
      // A tap on a shot that has a position leaves it there.
      if (widget.openShot?.xMm != null && !_moved) return;
      widget.onMove(id, point);
    }
    if (widget.haptics) HapticFeedback.lightImpact();
  }

  void _cancel() {
    if (_active == null) return;
    setState(() {
      _active = null;
      _point = null;
      _shotId = null;
    });
  }

  /// The series as it will be if the finger lifts now.
  Series get _preview {
    final point = _point, id = _shotId;
    if (point == null || id == null) return widget.series;
    return widget.series.copyWith(
      shots: [
        for (final shot in widget.series.shots)
          shot.id == id
              ? shot.copyWith(xMm: () => point.xMm, yMm: () => point.yMm)
              : shot,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final transform = widget.view.transform(size, widget.face);
        _publish(transform);
        final point = _point;
        final left =
            point != null && transform.toCanvas(point).dx > size.width / 2;
        // Over the whole stack, so that a second finger is seen anywhere.
        return Listener(
          key: const ValueKey('target'),
          behavior: HitTestBehavior.opaque,
          onPointerDown: _down,
          onPointerMove: _move,
          onPointerUp: (e) => _up(e, lifted: true),
          onPointerCancel: (e) => _up(e, lifted: false),
          child: Stack(
            key: _box,
            fit: StackFit.expand,
            children: [
              Semantics(
                label: 'Target',
                child: TargetView(
                  face: widget.face,
                  series: _preview,
                  transform: transform,
                  style: widget.style,
                  crosshair: point,
                ),
              ),
              if (point != null)
                Positioned(
                  top: 0,
                  left: left ? 0 : null,
                  right: left ? null : 0,
                  child: IgnorePointer(child: _magnifier(point, transform)),
                ),
              Positioned(
                right: 0,
                bottom: 0,
                // Heard before the listener over the stack.
                child: Listener(
                  onPointerDown: (e) => _onButton = e.pointer,
                  child: IconButton.filledTonal(
                    tooltip: 'Fit target',
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => setState(widget.view.reset),
                    icon: const Icon(Icons.fit_screen),
                  ),
                ),
              ),
              if (_message case final message?)
                Positioned(
                  left: 8,
                  right: 56,
                  bottom: 8,
                  child: IgnorePointer(child: _bubble(message)),
                ),
            ],
          ),
        );
      },
    );
  }

  /// After the frame, so that the graphs are not rebuilt during this one.
  void _publish(ViewTransform transform) {
    if (widget.transform.value == transform) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.transform.value = transform;
    });
  }

  Widget _magnifier(ModelPoint point, ViewTransform transform) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TargetMagnifier(
        face: widget.face,
        series: _preview,
        transform: transform,
        point: point,
        style: widget.style,
      ),
      Material(
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            computeZone(point, widget.face, widget.series.gaugeMm),
            key: const ValueKey('live-zone'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
    ],
  );

  Widget _bubble(String message) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: colors.inverseSurface,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            message,
            style: TextStyle(color: colors.onInverseSurface),
          ),
        ),
      ),
    );
  }
}
