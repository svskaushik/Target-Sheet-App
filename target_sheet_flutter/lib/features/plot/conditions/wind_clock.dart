import 'dart:math';

import 'package:flutter/material.dart';

/// Where the wind comes from as a clock hour, with the target at 12.
class WindClock extends StatelessWidget {
  const WindClock({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int? selected;

  /// Also reports a tap on the selected hour.
  final ValueChanged<int> onSelected;

  static const _button = 56.0;

  /// Far enough out that the twelve buttons do not overlap.
  static const _radius = 109.0;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox.square(
        dimension: 2 * _radius + _button,
        child: Stack(
          children: [
            const Center(
              child: SizedBox(
                width: 120,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('Target at 12'),
                ),
              ),
            ),
            for (var hour = 1; hour <= 12; hour++)
              Positioned(
                left: _radius * (1 + sin(hour * pi / 6)),
                top: _radius * (1 - cos(hour * pi / 6)),
                width: _button,
                height: _button,
                child: _hour(hour),
              ),
          ],
        ),
      ),
    );
  }

  Widget _hour(int hour) {
    const style = ButtonStyle(
      shape: WidgetStatePropertyAll(CircleBorder()),
      padding: WidgetStatePropertyAll(EdgeInsets.all(4)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final label = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text('$hour', semanticsLabel: "$hour o'clock"),
    );
    void onPressed() => onSelected(hour);
    final key = ValueKey('wind-$hour');
    return MergeSemantics(
      child: Semantics(
        selected: hour == selected,
        child: hour == selected
            ? FilledButton(
                key: key,
                onPressed: onPressed,
                style: style,
                child: label,
              )
            : OutlinedButton(
                key: key,
                onPressed: onPressed,
                style: style,
                child: label,
              ),
      ),
    );
  }
}
