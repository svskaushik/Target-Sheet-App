import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/database.dart' show utcNow;
import '../../../state/providers.dart';
import '../../../state/series_page_providers.dart';
import '../plot_providers.dart';
import '../sight_text.dart';

/// "Save 11 as your 600y elevation?" (04 §5.5, 02 §9). Nothing without a
/// rifle or an average corrected elevation, or in quiet mode. Wind is never
/// offered.
class SaveElevation extends ConsumerStatefulWidget {
  const SaveElevation({super.key, required this.series});

  final Series series;

  @override
  ConsumerState<SaveElevation> createState() => _SaveElevationState();
}

class _SaveElevationState extends ConsumerState<SaveElevation> {
  bool _declined = false;
  bool _failed = false;
  bool _busy = false;

  Future<void> _save(double elevation) async {
    if (_busy) return;
    _busy = true;
    final s = widget.series;
    final repository = ref.read(sightRecordRepositoryProvider);
    var failed = false;
    try {
      final current = await repository.current(
        rifleId: s.rifleId!,
        ammunitionId: s.ammunitionId,
        distance: Distance(s.distanceValue, s.distanceUnit),
      );
      final now = utcNow();
      await repository.add(
        SightRecord(
          id: const Uuid().v4(),
          createdAt: now,
          updatedAt: now,
          rifleId: s.rifleId!,
          ammunitionId: s.ammunitionId,
          distanceValue: s.distanceValue,
          distanceUnit: s.distanceUnit,
          elevationMoa: elevation,
          // The day's wind is not a zero, so the saved one is carried over.
          windZeroMoa: current == null || current.otherAmmunition
              ? 0
              : current.record.windZeroMoa,
          aperture: s.aperture,
          sourceSeriesId: s.id,
          recordedAt: s.shotAt,
        ),
      );
    } catch (_) {
      failed = true;
    }
    _busy = false;
    if (mounted) setState(() => _failed = failed);
  }

  @override
  Widget build(BuildContext context) {
    const nothing = SizedBox.shrink();
    final s = widget.series;
    final rifleId = s.rifleId;
    // Unknown settings count as quiet.
    final quiet = ref.watch(plotSettingsProvider).value?.quietMode ?? true;
    final average = suggestedSetting(s);
    if (_declined || quiet || rifleId == null || average == null) {
      return nothing;
    }
    final rifle = ref.watch(seriesRifleProvider(rifleId)).value;
    final records = ref.watch(seriesSightRecordsProvider(rifleId)).value;
    if (rifle == null || rifle.deletedAt != null || records == null) {
      return nothing;
    }
    final elevation = elevText(average.elev);
    final distance =
        '${s.distanceValue}${s.distanceUnit == DistanceUnit.yd ? 'y' : 'm'}';
    final saved = records.any(
      (r) => r.sourceSeriesId == s.id && r.elevationMoa == average.elev,
    );
    if (saved) return Text('Saved $elevation as your $distance elevation.');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Save $elevation as your $distance elevation?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (_failed) const Text('Not saved. Storage may be full.'),
        OverflowBar(
          alignment: MainAxisAlignment.end,
          spacing: 8,
          children: [
            TextButton(
              onPressed: () => setState(() => _declined = true),
              child: const Text('Not now'),
            ),
            OutlinedButton(
              onPressed: () => _save(average.elev),
              child: const Text('Save'),
            ),
          ],
        ),
      ],
    );
  }
}
