/// Starting a series and entering a past one, from Shoot or an empty Book
/// (04 §4, §12).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/repositories/settings_repository.dart';
import '../../state/session.dart';
import 'series_sheet.dart';
import 'shoot_providers.dart';

enum _Open { finish, discard }

/// Opens the sheet as [initial], starts what is chosen, then calls [onPlot].
///
/// [context] and [ref] must be a screen's, which outlives the button pressed.
Future<void> setUpSeries(
  BuildContext context,
  WidgetRef ref,
  SeriesSetup initial, {
  required VoidCallback onPlot,
}) async {
  final setup = await showModalBottomSheet<SeriesSetup>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SeriesSheet(initial: initial),
    ),
  );
  if (setup == null || !context.mounted) return;

  final session = ref.read(seriesSessionProvider.notifier);
  final open = await ref.read(seriesSessionProvider.future);
  if (!context.mounted) return;
  if (open != null && open.status == SeriesStatus.inProgress) {
    final answer = await _askAboutOpen(context, open);
    if (answer == null || !context.mounted) return;
    switch (answer) {
      case _Open.finish:
        // The finish sheet asks, so it is finished from there.
        if (conversionUnanswered(open)) return onPlot();
        // It closes at once; only the backup count is still to come.
        unawaited(session.finish());
      case _Open.discard:
        session.discard();
    }
  }

  final face = currentFaces(
    body: setup.body,
    unit: setup.unit,
  ).firstWhere((f) => f.distance.value == setup.distance);
  final rifle = ref
      .read(riflesProvider)
      .value
      ?.where((r) => r.id == setup.rifleId)
      .firstOrNull;
  await session.start(
    mode: setup.shotAt == null ? EntryMode.live : EntryMode.after,
    faceId: face.id,
    targetSystem: setup.system,
    countingShots: setup.countingShots,
    convertibleSighters: setup.sighters,
    rifle: rifle,
    ammunitionId: setup.ammunitionId,
    shotAt: setup.shotAt,
  );
  if (context.mounted) onPlot();
}

Future<_Open?> _askAboutOpen(BuildContext context, Series open) =>
    showDialog<_Open>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        content: Text('Your ${open.faceLabel} series is still in progress.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _Open.discard),
            child: const Text('Discard it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _Open.finish),
            child: const Text('Finish it'),
          ),
        ],
      ),
    );

/// "New series" and "Enter a past shoot", filled in from the last one. None
/// until what they need has loaded. [context] and [ref] as in [setUpSeries].
List<Widget> newSeriesButtons(
  BuildContext context,
  WidgetRef ref, {
  required VoidCallback onPlot,
}) {
  final settings =
      ref.watch(shootSettingsProvider).value ?? const AppSettings();
  final session = ref.watch(seriesSessionProvider);
  final finished = ref.watch(finishedSeriesProvider).value;
  final rifles = ref.watch(riflesProvider).value;
  final ammunition = ref.watch(ammunitionProvider).value;
  if (session.isLoading ||
      finished == null ||
      rifles == null ||
      ammunition == null) {
    return const [];
  }
  final open = session.value?.status == SeriesStatus.inProgress
      ? session.value
      : null;
  final s = setupFrom(
    open ?? finished.firstOrNull,
    settings: settings,
    rifles: rifles,
    ammunition: ammunition,
  );
  return [
    FilledButton(
      onPressed: () => setUpSeries(context, ref, s, onPlot: onPlot),
      style: FilledButton.styleFrom(minimumSize: const Size(48, 56)),
      child: const Text('New series'),
    ),
    OutlinedButton(
      onPressed: () => setUpSeries(context, ref, (
        body: s.body,
        unit: s.unit,
        distance: s.distance,
        countingShots: s.countingShots,
        sighters: s.sighters,
        rifleId: s.rifleId,
        ammunitionId: s.ammunitionId,
        system: s.system,
        shotAt: DateTime.now().toUtc(),
      ), onPlot: onPlot),
      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 56)),
      child: const Text('Enter a past shoot'),
    ),
  ];
}
