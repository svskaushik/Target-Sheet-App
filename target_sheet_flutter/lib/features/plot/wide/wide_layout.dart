import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Placeholder for landscape and tablets (04 §5.2). Task L8a fills it in. The
/// screen keeps the header and the bottom bar; this arranges the rest.
class WideLayout extends StatelessWidget {
  const WideLayout({
    super.key,
    required this.target,
    required this.elevationGraph,
    required this.windGraph,
    required this.shotStrip,
    required this.controls,
    required this.showGraphs,
    required this.leftHanded,
  });

  /// Give it a square. It keeps its state when moved.
  final Widget target;

  /// Each fills the space given: the elevation graph as tall as the target and
  /// level with it, the wind graph as wide and under it.
  final Widget elevationGraph, windGraph;

  final Widget shotStrip, controls;

  /// The Graphs button.
  final bool showGraphs;
  final bool leftHanded;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.min(constraints.maxWidth / 2, constraints.maxHeight);
      return Row(
        children: [
          SizedBox.square(dimension: side, child: target),
          Expanded(
            child: Column(
              children: [
                shotStrip,
                Expanded(
                  child: SingleChildScrollView(
                    child: showGraphs
                        ? Column(
                            children: [
                              SizedBox(height: side, child: elevationGraph),
                              SizedBox(
                                width: side,
                                height: 200,
                                child: windGraph,
                              ),
                            ],
                          )
                        : controls,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
