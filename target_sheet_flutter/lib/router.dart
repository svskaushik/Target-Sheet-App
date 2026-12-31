import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/book/detail/series_page.dart';
import 'features/onboarding/first_run_screen.dart';
import 'features/plot/plot_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/shell/shell_screen.dart';
import 'features/shoot/shoot_providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _Home()),
      GoRoute(path: '/plot', builder: (context, state) => const PlotScreen()),
      GoRoute(
        path: '/series/:id',
        builder: (context, state) => SeriesPage(
          seriesId: state.pathParameters['id']!,
          onEdit: () => context.push('/plot'),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// The first run until the rules notice has been accepted, then the tabs.
class _Home extends ConsumerWidget {
  const _Home();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(shootSettingsProvider);
    final seen = settings.value?.rulesNoticeSeen;
    if (seen == null) {
      return Scaffold(
        body: Center(
          child: settings.hasError
              ? const Text('Your data could not be opened.')
              : const CircularProgressIndicator(),
        ),
      );
    }
    return seen ? const ShellScreen() : const FirstRunScreen();
  }
}
