import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repositories/settings_repository.dart';
import 'features/shoot/shoot_providers.dart';
import 'router.dart';
import 'state/providers.dart';
import 'ui/system_bars.dart';
import 'ui/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(hideNavigationBar());
  runApp(ProviderScope(retry: (_, _) => null, child: const TargetSheetApp()));
}

class TargetSheetApp extends ConsumerWidget {
  const TargetSheetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts the purge. Nothing waits for it, and it may fail.
    ref.listen(startupProvider, (_, _) {});
    final theme =
        ref.watch(shootSettingsProvider).value?.theme ?? ThemeChoice.system;
    return MaterialApp.router(
      title: 'TargetSheet',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: theme == ThemeChoice.sunlight ? sunlightTheme : lightTheme,
      darkTheme: theme == ThemeChoice.sunlight ? null : darkTheme,
      themeMode: switch (theme) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light || ThemeChoice.sunlight => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
    );
  }
}
