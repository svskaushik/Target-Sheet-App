import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The narrowest the controls side gets on a tablet or a large window.
const double _minControls = 320;

/// The elevation graph's width, as a share of the target's.
const double _graphShare = 0.4;

/// Landscape and tablets (04 §5.2). The screen keeps the header and the bottom
/// bar; this arranges the rest.
class WideLayout extends StatelessWidget {
  const WideLayout({
    super.key,
    required this.target,
    required this.elevationGraph,
    required this.windGraph,
    required this.shotStrip,
    required this.controls,
    required this.shotTable,
    required this.showGraphs,
    required this.leftHanded,
  });

  /// Give it a square. It keeps its state when moved.
  final Widget target;

  /// Each fills the space given: the elevation graph as tall as the target and
  /// level with it, the wind graph as wide and under it.
  final Widget elevationGraph, windGraph;

  final Widget shotStrip, controls;

  /// Every shot, under the controls on a large screen. Null when [controls]
  /// already has it.
  final Widget? shotTable;

  /// The Graphs button. Only a phone needs it: larger screens always have both.
  final bool showGraphs;
  final bool leftHanded;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // The screen's height, so that the keyboard does not change the layout.
      return isPhone(MediaQuery.sizeOf(context))
          ? _phone(constraints.biggest)
          : _large(context, constraints.biggest);
    },
  );

  /// A phone in landscape, which shows the graphs only when asked.
  static bool isPhone(Size screen) => screen.height < 480;

  Widget _phone(Size size) {
    final side = math.min(size.width / 2, size.height);
    return _sides(
      SizedBox.square(dimension: side, child: target),
      Expanded(
        child: Column(
          children: [
            // With graphs up the strip goes below them, so that the elevation
            // graph starts level with the target.
            if (!showGraphs) _strip(size.height),
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(showGraphs),
                padding: showGraphs ? EdgeInsets.zero : _controlsPadding,
                child: showGraphs
                    ? Column(
                        children: [
                          SizedBox(height: side, child: elevationGraph),
                          SizedBox(width: side, height: 200, child: windGraph),
                          shotStrip,
                        ],
                      )
                    : controls,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _large(BuildContext context, Size size) {
    // Room for a graph's labels on both sides of its shots.
    final labels = MediaQuery.textScalerOf(context).scale(80);
    final minWidth = labels + 60, minHeight = labels / 2 + 80;
    final width = size.width - _minControls;
    final side = math.max(
      0.0,
      [
        width / (1 + _graphShare),
        width - minWidth,
        size.height / (1 + _graphShare),
        size.height - minHeight,
      ].reduce(math.min),
    );
    final graph = math.max(side * _graphShare, minWidth);
    final under = math.max(
      0.0,
      math.min(size.height - side, math.max(side * _graphShare, minHeight)),
    );
    return _sides(
      SizedBox(
        width: side + graph,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox.square(dimension: side, child: target),
                SizedBox(width: graph, height: side, child: elevationGraph),
              ],
            ),
            SizedBox(width: side, height: under, child: windGraph),
          ],
        ),
      ),
      Expanded(
        child: Column(
          children: [
            _strip(size.height),
            Expanded(
              child: SingleChildScrollView(
                padding: _controlsPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    controls,
                    if (shotTable case final table?) ...[
                      const Divider(),
                      table,
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _controlsPadding = EdgeInsets.symmetric(horizontal: 8);

  /// Scrolls only when the keyboard leaves less height than the strip needs.
  Widget _strip(double height) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: height),
    child: SingleChildScrollView(child: shotStrip),
  );

  Widget _sides(Widget picture, Widget other) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: leftHanded ? [other, picture] : [picture, other],
  );
}
