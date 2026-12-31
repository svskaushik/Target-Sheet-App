/// The Book: finished series grouped by day (04 §7).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../../state/providers.dart';
import '../../../state/save_queue.dart';
import '../../../state/session.dart';
import '../../../ui/empty_state.dart';
import '../../../ui/status_banner.dart';
import '../../shoot/shoot_providers.dart';
import 'book_providers.dart';
import 'recently_deleted_screen.dart';
import 'series_row.dart';

const _bodyNames = {
  RuleBody.nraUk: 'NRA UK',
  RuleBody.icfra: 'ICFRA / NRAA',
  RuleBody.dcra: 'DCRA',
};

/// A day heading, or one series under it.
typedef _Item = ({String? day, String? total, Series? series});

class BookScreen extends ConsumerStatefulWidget {
  const BookScreen({
    super.key,
    required this.onOpen,
    this.selectedId,
    this.actions = const [],
    this.emptyActions = const [],
  });

  /// Shows the series page.
  final void Function(String seriesId) onOpen;

  /// The series shown beside the list, to be marked in it.
  final String? selectedId;

  /// For the app bar, after the menu.
  final List<Widget> actions;

  /// Offered while there are no series.
  final List<Widget> emptyActions;

  @override
  ConsumerState<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends ConsumerState<BookScreen> {
  final _search = TextEditingController();
  Distance? _distance;
  String? _rifleId;
  RuleBody? _body;

  /// Swiped away, and perhaps not yet gone from the stream.
  final _hidden = <String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Series s) {
    if (_hidden.contains(s.id)) return false;
    if (_distance != null && _distanceOf(s) != _distance) return false;
    if (_rifleId != null && s.rifleId != _rifleId) return false;
    if (_body != null && faceById(s.faceId)?.body != _body) return false;
    final typed = _search.text.trim().toLowerCase();
    return typed.isEmpty ||
        [
          s.title,
          s.location,
          s.notes,
        ].any((text) => text.toLowerCase().contains(typed));
  }

  static Distance _distanceOf(Series s) =>
      Distance(s.distanceValue, s.distanceUnit);

  /// [series] is newest first, so each day is together.
  static List<_Item> _byDay(List<Series> series) {
    final days = <String, List<Series>>{};
    for (final s in series) {
      days.putIfAbsent(dayText(s.shotAt), () => []).add(s);
    }
    return [
      for (final MapEntry(key: day, value: all) in days.entries) ...[
        (day: day, total: _totalText(all), series: null),
        for (final s in all) (day: null, total: null, series: s),
      ],
    ];
  }

  static String _totalText(List<Series> all) {
    var points = 0, v = 0;
    for (final s in all) {
      final total = totalOf(s);
      points += total.points;
      v += total.v;
    }
    return 'Total $points.$v';
  }

  void _showAll() => setState(() {
    _search.clear();
    _distance = null;
    _rifleId = null;
    _body = null;
  });

  Future<void> _delete(String id) async {
    setState(() => _hidden.add(id));
    // The message outlives this screen, so Undo cannot use `ref`.
    final container = ProviderScope.containerOf(context);
    final repository = ref.read(seriesRepositoryProvider);
    final queue = ref.read(saveStateProvider.notifier);
    final session = ref.read(seriesSessionProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);

    final open = await ref.read(seriesSessionProvider.future);
    // Otherwise a later edit would bring it back.
    if (open?.id == id) await session.closeEdit();
    // Behind any write of this series that is still waiting.
    queue.delete(id);

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: const Text('Series deleted.'),
          duration: const Duration(seconds: 10),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              await queue.settle();
              await repository.restoreSeries(id);
              reloadSessionAfterRestore(container);
              if (mounted) setState(() => _hidden.remove(id));
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final finished = ref.watch(finishedSeriesProvider).value;
    final rifles = ref.watch(bookRifleNamesProvider).value ?? const {};
    // Restored from Recently deleted: no longer hidden.
    ref.listen(deletedSeriesProvider, (previous, next) {
      final before = {...?previous?.value?.map((s) => s.id)};
      final after = {...?next.value?.map((s) => s.id)};
      final back = before.difference(after);
      if (back.any(_hidden.contains)) setState(() => _hidden.removeAll(back));
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book'),
        actions: [_menu(), ...widget.actions],
      ),
      body: Column(
        children: [
          if (ref.watch(saveStateProvider) == SaveState.failed)
            StatusBanner(
              message: 'Not saved. Storage may be full.',
              actionLabel: 'Try again',
              onAction: () => ref.read(saveStateProvider.notifier).retry(),
            ),
          Expanded(
            child: finished == null
                ? const Center(child: CircularProgressIndicator())
                : Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: _list(finished, rifles),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _menu() => MenuAnchor(
    menuChildren: [
      MenuItemButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const RecentlyDeletedScreen(),
          ),
        ),
        child: const Text('Recently deleted'),
      ),
    ],
    builder: (context, menu, _) => IconButton(
      tooltip: 'More',
      icon: const Icon(Icons.more_vert),
      onPressed: () => menu.isOpen ? menu.close() : menu.open(),
    ),
  );

  Widget _list(List<Series> finished, Map<String, String> rifles) {
    if (finished.every((s) => _hidden.contains(s.id))) {
      return SingleChildScrollView(
        child: EmptyState(
          message: 'Your shoots will appear here.',
          actions: widget.emptyActions,
        ),
      );
    }
    final items = _byDay(finished.where(_matches).toList());

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _filters(finished, rifles)),
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              message: 'No series match.',
              actions: [
                OutlinedButton(
                  onPressed: _showAll,
                  child: const Text('Show all'),
                ),
              ],
            ),
          ),
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final (:day, :total, :series) = items[i];
            if (series == null) return _heading(day!, total!);
            return Dismissible(
              key: ValueKey(series.id),
              direction: DismissDirection.endToStart,
              background: _deleteBackground(),
              onDismissed: (_) => _delete(series.id),
              child: Column(
                children: [
                  Semantics(
                    selected: series.id == widget.selectedId,
                    child: Material(
                      color: series.id == widget.selectedId
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : Colors.transparent,
                      child: SeriesRow(
                        key: ValueKey('series-${series.id}'),
                        series: series,
                        rifle: rifles[series.rifleId],
                        onTap: () => widget.onOpen(series.id),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _heading(String day, String total) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Container(
        color: theme.colorScheme.surfaceContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(day, style: theme.textTheme.titleSmall),
            Text(total, style: theme.textTheme.titleSmall),
          ],
        ),
      ),
    );
  }

  Widget _deleteBackground() {
    final colors = Theme.of(context).colorScheme;
    return Container(
      color: colors.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(Icons.delete_outline, color: colors.onErrorContainer),
          Text('Delete', style: TextStyle(color: colors.onErrorContainer)),
        ],
      ),
    );
  }

  Widget _filters(List<Series> finished, Map<String, String> rifles) {
    final distances = {for (final s in finished) _distanceOf(s)}.toList()
      ..sort((a, b) => a.metres.compareTo(b.metres));
    final used = {for (final s in finished) ?s.rifleId};
    final bodies = {for (final s in finished) ?faceById(s.faceId)?.body};
    String distanceText(Distance d) => '${d.value} ${d.unit.name}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search title, place, notes',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(_search.clear),
                    ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _Filter(
                key: const ValueKey('filter-distance'),
                all: 'All distances',
                options: {for (final d in distances) d: distanceText(d)},
                selected: _distance,
                onSelected: (d) => setState(() => _distance = d),
              ),
              _Filter(
                key: const ValueKey('filter-rifle'),
                all: 'All rifles',
                options: {for (final id in used) id: ?rifles[id]},
                selected: _rifleId,
                onSelected: (id) => setState(() => _rifleId = id),
              ),
              _Filter(
                key: const ValueKey('filter-body'),
                all: 'All targets',
                options: {for (final b in bodies) b: _bodyNames[b]!},
                selected: _body,
                onSelected: (b) => setState(() => _body = b),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A button showing the choice made, with the others in a menu.
class _Filter<T extends Object> extends StatelessWidget {
  const _Filter({
    super.key,
    required this.all,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String all;
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T?> onSelected;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(onPressed: () => onSelected(null), child: Text(all)),
      for (final MapEntry(:key, :value) in options.entries)
        MenuItemButton(onPressed: () => onSelected(key), child: Text(value)),
    ],
    builder: (context, menu, _) {
      void toggle() => menu.isOpen ? menu.close() : menu.open();
      final label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(options[selected] ?? all)),
          const Icon(Icons.arrow_drop_down),
        ],
      );
      // Filled while it is narrowing the list.
      return selected == null
          ? OutlinedButton(onPressed: toggle, child: label)
          : FilledButton(onPressed: toggle, child: label);
    },
  );
}
