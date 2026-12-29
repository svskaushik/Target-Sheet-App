import 'package:flutter/material.dart';
import 'package:targetsheet_core/core.dart';

import 'conditions/conditions_entry.dart';
import 'dialogs.dart';

enum MoreAction {
  addByValue,
  extraSighter,
  goToScore,
  conversion,
  details,
  changeTarget,
  redo,
  discard,
}

Future<MoreAction?> showMoreMenu(
  BuildContext context, {
  required Series series,
  required bool extraArmed,
  required bool canRedo,
}) => showScrollingSheet<MoreAction>(context, (context) {
  Widget item(MoreAction action, String label, {bool enabled = true}) =>
      ListTile(
        title: Text(label),
        enabled: enabled,
        onTap: () => Navigator.pop(context, action),
      );
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      item(MoreAction.addByValue, 'Add shot by value'),
      item(
        MoreAction.extraSighter,
        extraArmed ? 'Cancel extra sighter' : 'Add extra sighter',
      ),
      item(
        MoreAction.goToScore,
        'Go to score',
        enabled: nextShotKind(series) == ShotKind.sighter,
      ),
      item(
        MoreAction.conversion,
        'Conversion',
        enabled: conversionOptions(series).length > 1,
      ),
      const ConditionsEntry(),
      item(MoreAction.details, 'Series details'),
      item(MoreAction.changeTarget, 'Change target'),
      item(MoreAction.redo, 'Redo', enabled: canRedo),
      if (series.status == SeriesStatus.inProgress)
        item(MoreAction.discard, 'Discard series'),
    ],
  );
});
