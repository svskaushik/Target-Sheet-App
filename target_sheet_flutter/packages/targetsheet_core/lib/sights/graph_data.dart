import '../model/series.dart';

enum GraphAxis { elevation, wind }

final class GraphPoint {
  const GraphPoint({
    required this.slot,
    required this.label,
    required this.valueMoa,
    required this.joined,
  });

  final int slot;
  final String label;
  final double valueMoa;
  final bool joined;
}

final class GraphData {
  const GraphData({
    required this.points,
    required this.meanMoa,
    required this.centreMoa,
    required this.slots,
  });

  final List<GraphPoint> points;
  final double? meanMoa;
  final double centreMoa;
  final int slots;
}

GraphData graphData(Series s, GraphAxis axis) => throw UnimplementedError();

/// Offset from the graph's centre. Elevation: value − centre, down is +.
/// Wind: centre − value, right is +.
double graphOffsetMoa(GraphAxis axis, double valueMoa, double centreMoa) =>
    throw UnimplementedError();
