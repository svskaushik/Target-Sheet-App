/// The Shoot tab (04 §4).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/repositories/settings_repository.dart';
import '../../state/save_queue.dart';
import '../../state/session.dart';
import '../../ui/empty_state.dart';
import '../../ui/score_text.dart';
import '../../ui/status_banner.dart';
import '../book/list/series_row.dart' show dayText;
import 'series_actions.dart';
import 'shoot_providers.dart';

class ShootScreen extends ConsumerStatefulWidget {
  const ShootScreen({
    super.key,
    required this.onPlot,
    required this.onResults,
    this.actions = const [],
  });

  /// Shows the series of [seriesSessionProvider].
  final VoidCallback onPlot;

  /// Shows the series page of a finished one.
  final void Function(String seriesId) onResults;

  /// For the app bar.
  final List<Widget> actions;

  @override
  ConsumerState<ShootScreen> createState() => _ShootScreenState();
}

class _ShootScreenState extends ConsumerState<ShootScreen> {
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
      appBar: AppBar(title: const Text('Shoot'), actions: widget.actions),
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
    final today = totalForDay(finished, DateTime.now());
    final actions = newSeriesButtons(context, ref, onPlot: widget.onPlot);

    if (open == null && finished.isEmpty) {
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
          Text('Recent shoots', style: Theme.of(context).textTheme.titleMedium),
          for (final series in lastThreeDistances(finished))
            _recent(series, setup(series)),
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

  /// A finished shoot: its results, and a separate button to repeat it.
  Widget _recent(Series series, SeriesSetup setup) {
    final rifleId = setup.rifleId;
    final saved = rifleId == null
        ? null
        : savedSetting(
            ref.watch(sightRecordsProvider(rifleId)).value ?? const [],
            setup.ammunitionId,
            Distance(series.distanceValue, series.distanceUnit),
          );
    final total = totalOf(series);
    final theme = Theme.of(context);
    final label = series.faceLabel;
    return Card(
      key: ValueKey('recent-$label'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: () => widget.onResults(series.id),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: theme.textTheme.titleMedium),
                            Wrap(
                              spacing: 12,
                              children: [
                                Text('${total.points}.${total.v}'),
                                Text(dayText(series.shotAt)),
                              ],
                            ),
                            Text(
                              'View results',
                              style: theme.textTheme.labelLarge!.copyWith(
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                if (saved != null)
                  Text('el ${elevationText(saved.record.elevationMoa)}'),
                FilledButton.tonalIcon(
                  key: ValueKey('again-$label'),
                  onPressed: () =>
                      setUpSeries(context, ref, setup, onPlot: widget.onPlot),
                  icon: const Icon(Icons.replay),
                  label: const Text('Shoot again'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
