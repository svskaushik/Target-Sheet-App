import 'dart:async';

import 'package:flutter/material.dart';

/// `label [−] value [+]`. Holding a button repeats it, and tapping the value
/// lets it be typed. It only shows [text]: the caller does the arithmetic and
/// reads what was typed.
class ValueStepper extends StatefulWidget {
  const ValueStepper({
    super.key,
    required this.label,
    required this.text,
    required this.onDecrement,
    required this.onIncrement,
    required this.onSubmitted,
    this.onEdit,
    this.keyboardType = const TextInputType.numberWithOptions(decimal: true),
  });

  final String label;

  /// Null when not set; shown as "–".
  final String? text;

  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  /// Called with the trimmed text when it is changed and not empty.
  final ValueChanged<String> onSubmitted;

  /// Replaces typing in place: tapping the value calls this instead.
  final VoidCallback? onEdit;

  final TextInputType keyboardType;

  @override
  State<ValueStepper> createState() => _ValueStepperState();
}

class _ValueStepperState extends State<ValueStepper> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_commit);
  }

  @override
  void dispose() {
    _focus.removeListener(_commit);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _edit() {
    if (widget.onEdit case final onEdit?) return onEdit();
    final text = widget.text ?? '';
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection(baseOffset: 0, extentOffset: text.length),
    );
    setState(() => _editing = true);
  }

  void _commit() {
    if (_focus.hasFocus || !_editing) return;
    setState(() => _editing = false);
    final typed = _controller.text.trim();
    if (typed.isNotEmpty && typed != widget.text) widget.onSubmitted(typed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.headlineSmall!.copyWith(
      color: theme.colorScheme.onSurface,
    );
    final shown = widget.text ?? '–';

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        Text(widget.label, style: theme.textTheme.titleMedium),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _StepButton(
              icon: Icons.remove,
              label: 'Decrease ${widget.label}',
              onStep: () => widget.onDecrement(),
            ),
            // The value gives way, never the buttons.
            if (_editing)
              Flexible(
                child: SizedBox(
                  width: MediaQuery.textScalerOf(context).scale(72),
                  child: Semantics(
                    label: widget.label,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      autofocus: true,
                      keyboardType: widget.keyboardType,
                      // A stylus would otherwise write, with no keyboard.
                      stylusHandwritingEnabled: false,
                      textInputAction: TextInputAction.done,
                      textAlign: TextAlign.center,
                      style: style,
                      onTapOutside: (_) => _focus.unfocus(),
                      onSubmitted: (_) => _focus.unfocus(),
                    ),
                  ),
                ),
              )
            else
              Flexible(
                child: Semantics(
                  button: true,
                  label: '${widget.label} ${widget.text ?? 'not set'}',
                  excludeSemantics: true,
                  onTap: _edit,
                  child: InkWell(
                    onTap: _edit,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 72,
                        minHeight: 56,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(shown, style: style),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            _StepButton(
              icon: Icons.add,
              label: 'Increase ${widget.label}',
              onStep: () => widget.onIncrement(),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepButton extends StatefulWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.onStep,
  });

  final IconData icon;
  final String label;
  final VoidCallback onStep;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _repeat;

  void _start() {
    widget.onStep();
    _repeat = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => widget.onStep(),
    );
  }

  void _stop() => _repeat?.cancel();

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The pointer is watched directly: a long press that is cancelled after it
    // has started reports nothing to GestureDetector.
    return Listener(
      onPointerUp: (_) => _stop(),
      onPointerCancel: (_) => _stop(),
      child: GestureDetector(
        excludeFromSemantics: true,
        onLongPress: _start,
        child: IconButton.outlined(
          onPressed: widget.onStep,
          style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
          icon: Icon(widget.icon, semanticLabel: widget.label),
        ),
      ),
    );
  }
}
