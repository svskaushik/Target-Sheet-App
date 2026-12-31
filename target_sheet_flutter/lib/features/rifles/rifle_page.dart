/// A rifle's sight table, and the history of one distance (04 §8).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../state/providers.dart';
import '../../state/rifles_providers.dart';
import '../../ui/empty_state.dart';
import '../plot/sight_text.dart';
import '../shoot/shoot_providers.dart';
import 'rifle_form.dart';
import 'rifle_widgets.dart';
import 'sight_form.dart';

String distanceText(Distance d) =>
    '${d.value}${d.unit == DistanceUnit.yd ? 'y' : 'm'}';

Distance _distanceOf(SightRecord r) =>
    Distance(r.distanceValue, r.distanceUnit);

/// The newest setting at each distance, yards first, shortest first.
List<SightRecord> sightTable(List<SightRecord> newestFirst) {
  final seen = <Distance>{};
  return [
    for (final r in newestFirst)
      if (seen.add(_distanceOf(r))) r,
  ]..sort((a, b) {
    final unit = a.distanceUnit.index.compareTo(b.distanceUnit.index);
    return unit != 0 ? unit : a.distanceValue.compareTo(b.distanceValue);
  });
}

class RiflePage extends ConsumerWidget {
  const RiflePage({super.key, required this.rifleId});

  final String rifleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rifle = ref
        .watch(riflesProvider)
        .value
        ?.where((r) => r.id == rifleId)
        .firstOrNull;
    final records = ref.watch(sightRecordsProvider(rifleId)).value;
    // Loaded before the form asks for it.
    final settings = ref.watch(shootSettingsProvider).value;

    void add() => openPage(
      context,
      SightForm(
        rifleId: rifleId,
        unit:
            records?.firstOrNull?.distanceUnit ??
            settings?.defaultUnit ??
            DistanceUnit.yd,
        last: records?.firstOrNull,
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(rifle?.name ?? ''),
        actions: [
          if (rifle != null)
            IconButton(
              tooltip: 'Rifle details',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final deleted = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(builder: (_) => RifleForm(rifle: rifle)),
                );
                if (deleted == true && context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        tooltip: 'Add setting',
        onPressed: records == null ? null : add,
        icon: const Icon(Icons.add),
        label: const Text('Add setting'),
      ),
      body: records == null
          ? const Center(child: CircularProgressIndicator())
          : PageBody(
              children: [
                if (records.isEmpty)
                  const EmptyState(
                    message: 'Finish a series, or add a setting by hand.',
                  ),
                for (final r in sightTable(records))
                  _SettingCard(
                    record: r,
                    title: distanceText(_distanceOf(r)),
                    onTap: () => openPage(
                      context,
                      SightHistoryPage(
                        rifleId: rifleId,
                        distance: _distanceOf(r),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class SightHistoryPage extends ConsumerWidget {
  const SightHistoryPage({
    super.key,
    required this.rifleId,
    required this.distance,
  });

  final String rifleId;
  final Distance distance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = [
      for (final r
          in ref.watch(sightRecordsProvider(rifleId)).value ??
              const <SightRecord>[])
        if (_distanceOf(r) == distance) r,
    ];

    return Scaffold(
      appBar: AppBar(title: Text('${distanceText(distance)} history')),
      floatingActionButton: FloatingActionButton(
        heroTag: null,
        tooltip: 'Add setting',
        onPressed: () => openPage(
          context,
          SightForm(
            rifleId: rifleId,
            unit: distance.unit,
            distance: distance.value,
            last: records.firstOrNull,
          ),
        ),
        child: const Icon(Icons.add),
      ),
      body: PageBody(
        children: [
          for (final r in records)
            _SettingCard(
              record: r,
              showSource: true,
              onDelete: () async {
                final repo = ref.read(sightRecordRepositoryProvider);
                final messenger = ScaffoldMessenger.of(context);
                await repo.delete(r.id);
                showUndo(
                  messenger,
                  'Setting deleted',
                  () => repo.restore(r.id),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _SettingCard extends ConsumerWidget {
  const _SettingCard({
    required this.record,
    this.title,
    this.showSource = false,
    this.onTap,
    this.onDelete,
  });

  final SightRecord record;
  final String? title;
  final bool showSource;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = record;
    final texts = MaterialLocalizations.of(context);
    final styles = Theme.of(context).textTheme;
    String date(DateTime at) => texts.formatShortDate(at.toLocal());
    final ammunition = r.ammunitionId == null
        ? null
        : ref.watch(ammunitionLabelProvider(r.ammunitionId!)).value;

    String? source;
    if (showSource) {
      if (r.sourceSeriesId case final id?) {
        final s = ref.watch(sourceSeriesProvider(id)).value;
        if (s != null) {
          source =
              'From ${s.faceLabel}, ${date(s.shotAt)}'
              '${s.deletedAt == null ? '' : ' (deleted)'}';
        }
      } else {
        source = 'Added by hand';
      }
    }

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) Text(title!, style: styles.titleLarge),
                    Text(
                      'el ${elevText(r.elevationMoa)} · '
                      'wind ${windText(r.windZeroMoa)}',
                      style: styles.titleMedium,
                    ),
                    if (r.aperture.isNotEmpty) Text('Aperture ${r.aperture}'),
                    ?(ammunition == null ? null : Text(ammunition)),
                    Text(date(r.recordedAt)),
                    if (r.note.isNotEmpty) Text(r.note),
                    ?(source == null ? null : Text(source)),
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete setting',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
