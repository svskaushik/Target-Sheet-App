/// The Shoot tab (04 §4).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/repositories/settings_repository.dart';
import '../../state/save_queue.dart';
import '../../state/session.dart';
import '../../ui/empty_state.dart';
import '../../ui/score_text.dart';
import '../../ui/status_banner.dart';
import 'series_sheet.dart';
import 'shoot_providers.dart';

enum _Open { finish, discard }

class ShootScreen extends ConsumerStatefulWidget {
  const ShootScreen({super.key, required this.onPlot});

  /// Shows the series of [seriesSessionProvider].
  final VoidCallback onPlot;

  @override
  ConsumerState<ShootScreen> createState() => _ShootScreenState();
}

class _ShootScreenState extends ConsumerState<ShootScreen> {
  Future<void> _setUp(SeriesSetup initial) async {
    final setup = await showModalBottomSheet<SeriesSetup>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SeriesSheet(initial: initial),
      ),
    );
    if (setup == null || !mounted) return;

    final session = ref.read(seriesSessionProvider.notifier);
    final open = await ref.read(seriesSessionProvider.future);
    if (!mounted) return;
    if (open != null && open.status == SeriesStatus.inProgress) {
      final answer = await _askAboutOpen(open);
      if (answer == null || !mounted) return;
      switch (answer) {
        case _Open.finish:
          // The finish sheet asks, so it is finished from there.
          if (conversionUnanswered(open)) return widget.onPlot();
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
    if (mounted) widget.onPlot();
  }

  Future<_Open?> _askAboutOpen(Series open) => showDialog<_Open>(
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

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(shootSettingsProvider).value ?? const AppSettings();
    final session = ref.watch(seriesSessionProvider);
    final finished = ref.watch(finishedSeriesProvider).value;
    // Kept loaded, for the sheet and for starting.
    final rifles = ref.watch(riflesProvider).value;
    final ammunition = ref.watch(ammunitionProvider).value;
    final saveState = ref.watch(saveStateProvider);
    final open = session.value?.status == SeriesStatus.inProgress
        ? session.value
        : null;

    SeriesSetup setup(Series? last) => setupFrom(
      last,
      settings: settings,
      rifles: rifles!,
      ammunition: ammunition!,
    );
    final ready =
        !session.isLoading &&
        finished != null &&
        rifles != null &&
        ammunition != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Shoot')),
      body: Column(
        children: [
          if (saveState == SaveState.failed)
            StatusBanner(
              message: 'Not saved. Storage may be full.',
              actionLabel: 'Try again',
              onAction: () => ref.read(saveStateProvider.notifier).retry(),
            ),
          Expanded(
            child: !ready
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: _content(open, finished, setup),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _content(
    Series? open,
    List<Series> finished,
    SeriesSetup Function(Series?) setup,
  ) {
    final last = open ?? finished.firstOrNull;
    final today = totalForDay(finished, DateTime.now());
    final actions = [
      FilledButton(
        onPressed: () => _setUp(setup(last)),
        style: FilledButton.styleFrom(minimumSize: const Size(48, 56)),
        child: const Text('New series'),
      ),
      OutlinedButton(
        onPressed: () {
          final now = DateTime.now().toUtc();
          final s = setup(last);
          _setUp((
            body: s.body,
            unit: s.unit,
            distance: s.distance,
            countingShots: s.countingShots,
            sighters: s.sighters,
            rifleId: s.rifleId,
            ammunitionId: s.ammunitionId,
            system: s.system,
            shotAt: now,
          ));
        },
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 56)),
        child: const Text('Enter a past shoot'),
      ),
    ];

    if (last == null) {
      return EmptyState(
        message: 'Your shoots will appear here.',
        actions: actions,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (open != null) _inProgress(open),
        if (finished.isNotEmpty) ...[
          Text(
            'Start again at',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final series in lastThreeDistances(finished))
            _again(series, setup(series)),
        ],
        ...actions,
        if (today.series > 0)
          Text(
            'Today: ${today.series} series · ${today.points}.${today.v}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
      ],
    );
  }

  Widget _inProgress(Series open) {
    final total = totalOf(open);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 12,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In progress',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(open.faceLabel),
                ScoreText(
                  points: total.points,
                  v: total.v,
                  fired: total.fired,
                  of: open.countingShots,
                ),
              ],
            ),
            FilledButton(
              onPressed: widget.onPlot,
              style: FilledButton.styleFrom(minimumSize: const Size(48, 56)),
              child: const Text('Resume'),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens the sheet as [series] was set up, so that Start repeats it.
  Widget _again(Series series, SeriesSetup setup) {
    final rifleId = setup.rifleId;
    final saved = rifleId == null
        ? null
        : savedSetting(
            ref.watch(sightRecordsProvider(rifleId)).value ?? const [],
            setup.ammunitionId,
            Distance(series.distanceValue, series.distanceUnit),
          );
    final total = totalOf(series);
    return OutlinedButton(
      key: ValueKey('again-${series.faceLabel}'),
      onPressed: () => _setUp(setup),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 56),
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.all(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(series.faceLabel),
                if (saved != null)
                  Text('el ${elevationText(saved.record.elevationMoa)}'),
                Text('${total.points}.${total.v}'),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
