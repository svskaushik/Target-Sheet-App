import 'package:flutter/material.dart';

class Choice<T> {
  const Choice(this.value, this.label, {this.semanticLabel});

  final T value;
  final String label;

  /// Read aloud instead of [label], for labels that are symbols.
  final String? semanticLabel;
}

/// One-tap choices in a row that wraps when it runs out of room. The selected
/// one is filled, the rest outlined. A tap on the selected one is reported too.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelected,
  });

  final List<Choice<T>> choices;
  final T? selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 2,
      children: [for (final choice in choices) _button(choice)],
    );
  }

  Widget _button(Choice<T> choice) {
    final isSelected = choice.value == selected;
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(48, 56)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
    );
    void onPressed() => onSelected(choice.value);
    final label = Text(choice.label, semanticsLabel: choice.semanticLabel);

    return MergeSemantics(
      child: Semantics(
        selected: isSelected,
        child: isSelected
            ? FilledButton(onPressed: onPressed, style: style, child: label)
            : OutlinedButton(onPressed: onPressed, style: style, child: label),
      ),
    );
  }
}
