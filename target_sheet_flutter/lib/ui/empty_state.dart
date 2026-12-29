import 'package:flutter/material.dart';

/// What a screen shows when it has nothing yet (04 §12). It does not scroll:
/// put it in a scrolling parent.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message, this.actions = const []});

  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}
