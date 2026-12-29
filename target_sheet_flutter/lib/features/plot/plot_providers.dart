import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../data/repositories/settings_repository.dart';
import '../../state/providers.dart';

final plotSettingsProvider = StreamProvider<AppSettings>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(),
);

/// Keeps the screen on, or lets it sleep.
final wakeLockProvider = Provider<Future<void> Function(bool)>(
  (_) =>
      (on) => WakelockPlus.toggle(enable: on),
);
