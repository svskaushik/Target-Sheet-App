import 'package:flutter/material.dart';

/// A problem that stays on screen until it is fixed, such as a failed save.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.errorContainer,
          border: Border.all(color: colors.error, width: 2),
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Icon(Icons.error_outline, color: colors.onErrorContainer),
            Text(message, style: TextStyle(color: colors.onErrorContainer)),
            if (actionLabel case final label?)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: colors.onErrorContainer,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                child: Text(label),
              ),
          ],
        ),
      ),
    );
  }
}
