import 'package:flutter/material.dart';

/// A score as `50.7`, or `19.1 · 4 of 10` with the shots counted (02 §3.3).
class ScoreText extends StatelessWidget {
  const ScoreText({
    super.key,
    required this.points,
    required this.v,
    this.fired,
    this.of,
  }) : assert((fired == null) == (of == null));

  final int points;
  final int v;
  final int? fired;
  final int? of;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final counted = fired == null ? '' : ' · $fired of $of';

    return Text(
      '$points.$v$counted',
      style: theme.textTheme.headlineSmall!.copyWith(
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
