import 'package:flutter/material.dart';

/// Placeholder for the lower part of a past shoot (04 §6). Task L8b fills it
/// in; until then it shows the live controls, [child].
class QuickTable extends StatelessWidget {
  const QuickTable({
    super.key,
    required this.openShotId,
    required this.onOpenShot,
    required this.child,
  });

  /// The row a touch on the target gives a position to.
  final String? openShotId;
  final ValueChanged<String?> onOpenShot;

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
