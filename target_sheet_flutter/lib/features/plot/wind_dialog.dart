import 'package:flutter/material.dart';

import 'sight_text.dart';

/// Asks for a wind setting as a number and a side, so that nothing has to be
/// spelled and no side is guessed. Null if cancelled. Right is positive.
Future<double?> showWindDialog(BuildContext context, double? current) =>
    showDialog<double>(
      context: context,
      builder: (context) => _WindDialog(current: current),
    );

class _WindDialog extends StatefulWidget {
  const _WindDialog({required this.current});

  final double? current;

  @override
  State<_WindDialog> createState() => _WindDialogState();
}

class _WindDialogState extends State<_WindDialog> {
  late final _text = TextEditingController(
    text: elevText(widget.current?.abs()),
  );

  @override
  void initState() {
    super.initState();
    _text.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _text.text.length,
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// [side] is 1 for right and -1 for left.
  void _done(int side) {
    final value = parseElev(_text.text);
    // Stays open until there is a number to put on that side.
    if (value == null || value < 0) return;
    Navigator.pop(context, value == 0 ? 0.0 : side * value);
  }

  @override
  Widget build(BuildContext context) {
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(96, 56)),
    );
    return AlertDialog(
      scrollable: true,
      title: const Text('Wind'),
      content: TextField(
        controller: _text,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        // A stylus would otherwise write, with no keyboard.
        stylusHandwritingEnabled: false,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
        decoration: const InputDecoration(labelText: 'MOA'),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => _done(-1),
          style: style,
          child: const Text('Left'),
        ),
        FilledButton(
          onPressed: () => _done(1),
          style: style,
          child: const Text('Right'),
        ),
      ],
    );
  }
}
