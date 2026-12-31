import 'package:flutter/material.dart';

import '../../ui/status_banner.dart';

/// A scrolling column, kept to a readable width on a tablet.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    // Room for the floating button.
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: children,
        ),
      ),
    ),
  );
}

/// Every field here takes a stylus as a tap: with handwriting on, a stylus
/// user gets no keyboard.
class Field extends StatelessWidget {
  const Field({
    super.key,
    required this.name,
    required this.label,
    required this.controller,
    this.error,
    this.keyboardType,
    this.autofocus = false,
  });

  /// The key of the text field.
  final String name;
  final String label;
  final TextEditingController controller;
  final String? error;
  final TextInputType? keyboardType;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => TextField(
    key: ValueKey(name),
    controller: controller,
    autofocus: autofocus,
    keyboardType: keyboardType,
    textInputAction: TextInputAction.next,
    stylusHandwritingEnabled: false,
    decoration: InputDecoration(
      labelText: label,
      errorText: error,
      errorMaxLines: 3,
    ),
  );
}

/// A form with Save kept in reach at the bottom.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.failed,
    required this.onSave,
    required this.children,
  });

  final String title;

  /// The last save did not happen.
  final bool failed;
  final VoidCallback onSave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: Column(
        children: [
          if (failed)
            StatusBanner(
              message: 'Not saved. Storage may be full.',
              actionLabel: 'Try again',
              onAction: onSave,
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton(
              onPressed: onSave,
              style: FilledButton.styleFrom(minimumSize: const Size(160, 56)),
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Every delete can be undone, for 10 seconds (03 §1).
void showUndo(
  ScaffoldMessengerState messenger,
  String message,
  Future<void> Function() undo,
) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 10),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}

void openPage(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
