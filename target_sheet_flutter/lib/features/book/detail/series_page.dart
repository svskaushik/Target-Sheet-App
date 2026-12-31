/// The results of one finished series (04 §7).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/database.dart' show utcNow;
import '../../../data/repositories/settings_repository.dart';
import '../../../rendering/graphs/shot_graph.dart';
import '../../../rendering/target/target_style.dart';
import '../../../rendering/target/target_view.dart';
import '../../../rendering/target/view_transform.dart';
import '../../../state/providers.dart';
import '../../../state/save_queue.dart';
import '../../../state/series_page_providers.dart';
import '../../../state/session.dart';
import '../../../ui/choice_row.dart';
import '../../../ui/score_text.dart';
import '../../../ui/status_banner.dart';
import '../../plot/shot_table.dart';
import '../list/series_row.dart' show dayText;
import '../../plot/sight_text.dart';

/// From this width the target and graphs sit beside the figures.
const double _twoColumns = 720;

/// From this width the elevation graph sits beside the target.
const double _graphBeside = 480;

/// The elevation graph's width, as a share of the target's.
const double _graphShare = 0.4;

class SeriesPage extends ConsumerStatefulWidget {
  const SeriesPage({
    super.key,
    required this.seriesId,
    required this.onEdit,
    this.actions = const [],
  });

  final String seriesId;

  /// Shows the series of [seriesSessionProvider].
  final VoidCallback onEdit;

  /// For the app bar.
  final List<Widget> actions;

  @override
  ConsumerState<SeriesPage> createState() => _SeriesPageState();
}

class _SeriesPageState extends ConsumerState<SeriesPage> {
  GroupView _view = GroupView.sightChangesRemoved;
  bool _mm = false;
  bool _deleted = false;

  /// An action is running, so a second tap is ignored.
  bool _busy = false;

  @override
  void didUpdateWidget(SeriesPage old) {
    super.didUpdateWidget(old);
    if (old.seriesId != widget.seriesId) _deleted = false;
  }

  Future<void> _once(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  Future<void> _edit() => _once(() async {
    await ref.read(seriesSessionProvider.notifier).openForEdit(widget.seriesId);
    if (mounted) widget.onEdit();
  });

  Future<void> _delete() => _once(() async {
    final id = widget.seriesId;
    final queue = ref.read(saveStateProvider.notifier);
    if (ref.read(seriesSessionProvider).value?.id == id) {
      await ref.read(seriesSessionProvider.notifier).closeEdit();
    }
    // Through the queue, so that no earlier save can bring it back.
    queue.delete(id);
    if (mounted) setState(() => _deleted = true);
  });

  Future<void> _restore() => _once(() async {
    final id = widget.seriesId;
    final queue = ref.read(saveStateProvider.notifier);
    final repository = ref.read(seriesRepositoryProvider);
    await queue.retry();
    // Still not deleted: the banner is showing.
    if (queue.pending.any((w) => w.id == id)) return;
    try {
      await repository.restoreSeries(id);
    } catch (_) {
      _notSaved();
      return;
    }
    if (mounted) setState(() => _deleted = false);
  });

  Future<void> _saveSetting(Series s, double elevation) => _once(() async {
    final repository = ref.read(sightRecordRepositoryProvider);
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
      _notSaved();
    }
  });

  void _notSaved() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Not saved. Storage may be full.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(finishedSeriesByIdProvider(widget.seriesId));
    final saveState = ref.watch(saveStateProvider);
    final series = loaded.value;

    return Scaffold(
      appBar: AppBar(
        actions: widget.actions,
        title: series == null
            ? null
            : FittedBox(fit: BoxFit.scaleDown, child: Text(series.faceLabel)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (saveState == SaveState.failed)
              StatusBanner(
                message: 'Not saved. Storage may be full.',
                actionLabel: 'Try again',
                onAction: () => ref.read(saveStateProvider.notifier).retry(),
              ),
            Expanded(
              child: _deleted
                  ? _message(
                      'Series deleted.',
                      action: FilledButton(
                        onPressed: _restore,
                        child: const Text('Undo'),
                      ),
                    )
                  : series != null
                  ? _page(series)
                  : loaded.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _message(
                      loaded.hasError
                          ? 'Your data could not be opened.'
                          : 'This series is no longer here.',
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(String text, {Widget? action}) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(text, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    ),
  );

  Widget _page(Series series) {
    final face = faceById(series.faceId);
    final theme = ref.watch(seriesPageSettingsProvider).value?.theme;
    final style = theme == ThemeChoice.sunlight
        ? TargetStyle.sunlight
        : TargetStyle.standard;

    return LayoutBuilder(
      builder: (context, constraints) {
        final summary = _summary(context, series, face);
        final figures = _figures(context, series, face);
        final two = constraints.maxWidth >= _twoColumns;

        Widget pictures(double width) => face == null
            ? const SizedBox.shrink()
            : _pictures(
                context,
                series,
                face,
                style,
                width: width,
                height: constraints.maxHeight,
              );

        // Built whole, not lazily: a page is short, and every part stays
        // reachable by a screen reader.
        Widget scroll(List<Widget> children) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: children,
          ),
        );
        Widget padded(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: child,
        );

        if (!two) {
          return scroll([
            padded(summary),
            // Edge to edge, so that the graphs line up with the target.
            pictures(constraints.maxWidth),
            padded(figures),
          ]);
        }
        final left = constraints.maxWidth * 0.55;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: left, child: scroll([pictures(left)])),
            Expanded(child: scroll([padded(summary), padded(figures)])),
          ],
        );
      },
    );
  }

  /// Score, when, and what can be done.
  Widget _summary(BuildContext context, Series series, TargetFace? face) {
    final total = totalOf(series);
    final words = MaterialLocalizations.of(context);
    final shot = series.shotAt.toLocal();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (series.title.isNotEmpty)
          Text(series.title, style: Theme.of(context).textTheme.titleLarge),
        ScoreText(
          points: total.points,
          v: total.v,
          fired: total.fired,
          of: series.countingShots,
        ),
        Text(
          '${dayText(series.shotAt)} · '
          '${words.formatTimeOfDay(TimeOfDay.fromDateTime(shot))}',
        ),
        if (face == null)
          const Text(
            'This series uses a target this version does not know. '
            'Scores are kept.',
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (face != null)
              FilledButton.icon(
                onPressed: _edit,
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
              ),
            OutlinedButton.icon(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
            ),
          ],
        ),
      ],
    );
  }

  /// The target with its graphs, on one scale.
  Widget _pictures(
    BuildContext context,
    Series series,
    TargetFace face,
    TargetStyle style, {
    required double width,
    required double height,
  }) {
    // Room for a graph's labels, as on the plot screen.
    final labels = MediaQuery.textScalerOf(context).scale(80);
    final beside = width >= _graphBeside;
    final side = beside
        ? [
            width / (1 + _graphShare),
            width - labels - 60,
            math.max(240.0, height - 16),
          ].reduce(math.min)
        : width;
    final transform = ViewTransform.fit(Size.square(side), face);

    Widget graph(GraphAxis axis, String name) => Semantics(
      label: name,
      image: true,
      child: ShotGraph(
        series: series,
        axis: axis,
        transform: transform,
        style: style,
      ),
    );
    final target = Semantics(
      label: 'Target with shots',
      image: true,
      child: SizedBox.square(
        dimension: side,
        child: TargetView(
          face: face,
          series: series,
          transform: transform,
          style: style,
        ),
      ),
    );
    final elevation = graph(GraphAxis.elevation, 'Elevation graph');
    final wind = SizedBox(
      width: side,
      height: math.max(side * _graphShare, labels / 2 + 80),
      child: graph(GraphAxis.wind, 'Wind graph'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (beside)
          Row(
            children: [
              target,
              SizedBox(
                width: math.max(side * _graphShare, labels + 60),
                height: side,
                child: elevation,
              ),
            ],
          )
        else
          target,
        wind,
        if (!beside) ...[
          const SizedBox(height: 8),
          SizedBox(width: side, height: side, child: elevation),
        ],
      ],
    );
  }

  /// Everything in words and numbers.
  Widget _figures(BuildContext context, Series series, TargetFace? face) {
    final heading = Theme.of(context).textTheme.titleMedium;
    final conditions = _conditions(series.conditionsJson);
    final rifle = series.rifleId == null
        ? null
        : ref.watch(seriesRifleProvider(series.rifleId!)).value;
    final ammunition = series.ammunitionId == null
        ? null
        : ref.watch(seriesAmmunitionProvider(series.ammunitionId!)).value;
    String named(String name, DateTime? deleted) =>
        deleted == null ? name : '$name (deleted)';
    final details = [
      if (rifle != null) 'Rifle: ${named(rifle.name, rifle.deletedAt)}',
      if (ammunition != null)
        'Ammunition: ${named(ammunition.name, ammunition.deletedAt)}',
      if (series.aperture.isNotEmpty) 'Aperture: ${series.aperture}',
      if (series.location.isNotEmpty) 'Location: ${series.location}',
      if (series.targetNumber.isNotEmpty)
        'Target number: ${series.targetNumber}',
    ];

    Widget section(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(title, style: heading),
        ...children,
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        section('Group size', _group(series)),
        section(
          'Average corrected',
          _corrected(series, rifle, canSave: face != null),
        ),
        // Nothing to tap: editing is done on the plot screen.
        section('Shots', [
          IgnorePointer(
            child: ShotTable(
              series: series,
              currentId: null,
              nextLabel: null,
              onShot: (_) {},
              onNext: () {},
            ),
          ),
        ]),
        if (conditions.isNotEmpty)
          section('Conditions', [for (final line in conditions) Text(line)]),
        if (series.notes.isNotEmpty) section('Notes', [Text(series.notes)]),
        if (details.isNotEmpty)
          section('Details', [for (final line in details) Text(line)]),
      ],
    );
  }

  List<Widget> _group(Series series) {
    final stats = groupStats(series, _view);
    final mmPerMoa = Distance(
      series.distanceValue,
      series.distanceUnit,
    ).mmPerMoa;
    String size(double moa) => _mm
        ? '${(moa * mmPerMoa).toStringAsFixed(0)} mm'
        : '${moa.toStringAsFixed(2)} MOA';
    return [
      ChoiceRow<GroupView>(
        choices: const [
          Choice(GroupView.sightChangesRemoved, 'Sight changes removed'),
          Choice(GroupView.asShot, 'As shot'),
        ],
        selected: _view,
        onSelected: (view) => setState(() => _view = view),
      ),
      if (stats == null)
        const Text('Needs two plotted shots.')
      else ...[
        ChoiceRow<bool>(
          choices: const [Choice(false, 'MOA'), Choice(true, 'mm')],
          selected: _mm,
          onSelected: (mm) => setState(() => _mm = mm),
        ),
        Text('Extreme spread: ${size(stats.extremeSpreadMoa)}'),
        Text('Mean radius: ${size(stats.meanRadiusMoa)}'),
        Text('Height: ${size(stats.heightMoa)}'),
        Text('Width: ${size(stats.widthMoa)}'),
      ],
    ];
  }

  /// The setting that would have centred the group, and keeping its elevation.
  List<Widget> _corrected(
    Series series,
    Rifle? rifle, {
    required bool canSave,
  }) {
    final average = suggestedSetting(series);
    if (average == null) return const [Text('Needs two plotted shots.')];
    final distance =
        '${series.distanceValue}'
        '${series.distanceUnit == DistanceUnit.yd ? 'y' : 'm'}';
    final records = rifle == null
        ? null
        : ref.watch(seriesSightRecordsProvider(rifle.id)).value;
    final saved =
        records?.any(
          (r) =>
              r.sourceSeriesId == series.id && r.elevationMoa == average.elev,
        ) ??
        false;
    return [
      Text(
        'Elevation ${elevText(average.elev)} · Wind ${windText(average.wind)}',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      if (canSave && records != null && rifle!.deletedAt == null)
        if (saved)
          Text('Saved ${elevText(average.elev)} as your $distance elevation.')
        else
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => _saveSetting(series, average.elev),
              icon: const Icon(Icons.bookmark_add_outlined),
              label: const Text('Save sight setting'),
            ),
          ),
    ];
  }

  /// One line for each condition recorded. None if they cannot be read.
  static List<String> _conditions(String json) {
    final Conditions c;
    try {
      c = Conditions.fromJson(jsonDecode(json) as Map<String, Object?>);
    } on Object {
      return const [];
    }
    return [
      if (c.windFrom != null) 'Wind from ${c.windFrom} o\'clock',
      if (c.flag != null) 'Flag ${c.flag}',
      if (c.light != null) 'Light: ${c.light!.name}',
      if (c.weather.isNotEmpty)
        'Weather: ${c.weather.map((w) => w.name).join(', ')}',
      if (c.mirage != null) 'Mirage: ${_words(c.mirage!.name)}',
      if (c.tempC != null) '${elevText(c.tempC)} °C',
      if (c.notes case final notes? when notes.isNotEmpty) notes,
    ];
  }

  /// `slowLeft` as `slow left`.
  static String _words(String name) =>
      name.replaceAllMapped(RegExp('[A-Z]'), (m) => ' ${m[0]!.toLowerCase()}');
}
