import 'package:go_router/go_router.dart';

import 'screens/menu/menu_screen.dart';
import 'screens/options/options_screen.dart';
import 'screens/scorecard_list/scorecard_list_screen.dart';
import 'screens/select/select_screen.dart';
import 'screens/shoot/shoot_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => MenuScreen(
        onNewString:  () => context.push('/select'),
        onScorecards: () => context.push('/scorecards'),
        onOptions:    () => context.push('/options'),
        onShoot:      () => context.push('/shoot'),
      ),
    ),
    GoRoute(
      path: '/select',
      builder: (context, state) => SelectScreen(
        onSelected: (_) => context.push('/shoot'),
      ),
    ),
    GoRoute(
      path: '/shoot',
      builder: (context, state) => const ShootScreen(),
    ),
    GoRoute(
      path: '/scorecards',
      builder: (context, state) => const ScorecardListScreen(),
    ),
    GoRoute(
      path: '/options',
      builder: (context, state) => const OptionsScreen(),
    ),
  ],
);
