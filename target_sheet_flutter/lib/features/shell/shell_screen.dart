/// The three tabs, as a side rail on large screens (04 §2).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../book/detail/series_page.dart';
import '../book/list/book_screen.dart';
import '../rifles/rifles_screen.dart';
import '../shoot/series_actions.dart';
import '../shoot/shoot_providers.dart';
import '../shoot/shoot_screen.dart';

/// From this width there is a rail, and the Book shows a series beside its list.
const double _wide = 840;

const _tabs = [
  (label: 'Shoot', icon: Icons.gps_fixed),
  (label: 'Book', icon: Icons.menu_book),
  (label: 'Rifles', icon: Icons.tune),
];

void _plot(BuildContext context) => context.push('/plot');
void _series(BuildContext context, String id) => context.push('/series/$id');

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _tab = 0;

  /// The tabs keep their state when turning the screen brings in the rail.
  final _pages = GlobalKey();

  void _select(int tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= _wide;
    final pages = IndexedStack(
      key: _pages,
      index: _tab,
      children: [
        ShootScreen(
          onPlot: () => _plot(context),
          onResults: (id) => _series(context, id),
          actions: const [_SettingsGear()],
        ),
        const _BookTab(),
        const RiflesScreen(actions: [_SettingsGear()]),
      ],
    );

    final shell = Scaffold(
      body: !wide
          ? pages
          : Row(
              children: [
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    scrollable: true,
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: _tab,
                    onDestinationSelected: _select,
                    destinations: [
                      for (final t in _tabs)
                        NavigationRailDestination(
                          icon: Icon(t.icon),
                          label: Text(t.label),
                        ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeLeft: true,
                    child: pages,
                  ),
                ),
              ],
            ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: _select,
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(icon: Icon(t.icon), label: t.label),
              ],
            ),
    );
    // Back goes to Shoot before it leaves the app.
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: shell,
    );
  }
}

class _SettingsGear extends StatelessWidget {
  const _SettingsGear();

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Settings',
    icon: const Icon(Icons.settings),
    onPressed: () => context.push('/settings'),
  );
}

/// The Book, with the chosen series beside it where there is room (04 §7).
class _BookTab extends ConsumerStatefulWidget {
  const _BookTab();

  @override
  ConsumerState<_BookTab> createState() => _BookTabState();
}

class _BookTabState extends ConsumerState<_BookTab> {
  String? _selected;

  /// The search and filters stay when the series page comes or goes.
  final _list = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final finished = ref.watch(finishedSeriesProvider).value;
    final selected = _selected;
    // Kept while a series is chosen, so that deleting it can be undone there.
    final split =
        width >= _wide && (selected != null || (finished?.isNotEmpty ?? false));
    const gear = [_SettingsGear()];

    final book = BookScreen(
      key: _list,
      selectedId: split ? selected : null,
      onOpen: (id) =>
          split ? setState(() => _selected = id) : _series(context, id),
      // Beside a series, the gear belongs at the top right of that.
      actions: split ? const [] : gear,
      emptyActions: newSeriesButtons(
        context,
        ref,
        onPlot: () => _plot(context),
      ),
    );
    if (!split) return book;

    return Row(
      children: [
        SizedBox(width: (width * 0.33).clamp(320, 420), child: book),
        const VerticalDivider(width: 1),
        Expanded(
          child: selected == null
              ? Scaffold(
                  appBar: AppBar(actions: gear),
                  body: const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Choose a shoot to see its results.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                )
              : SeriesPage(
                  key: ValueKey(selected),
                  seriesId: selected,
                  onEdit: () => _plot(context),
                  actions: gear,
                ),
        ),
      ],
    );
  }
}
