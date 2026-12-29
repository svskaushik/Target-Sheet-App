import 'package:flutter/material.dart';

/// Placeholder for the conditions entry under More. Task B4 fills it in.
class ConditionsEntry extends StatelessWidget {
  const ConditionsEntry({super.key});

  @override
  Widget build(BuildContext context) => const ListTile(
    title: Text('Conditions'),
    subtitle: Text('Not available yet'),
    enabled: false,
  );
}
