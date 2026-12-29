import 'dart:async';

import 'package:alchemist/alchemist.dart';

/// Only the CI images are kept: they are the same on every machine and are made
/// by the update-goldens workflow (docs/spec/05-architecture.md section 6).
Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    AlchemistConfig.runWithConfig(
      config: const AlchemistConfig(
        platformGoldensConfig: PlatformGoldensConfig(enabled: false),
      ),
      run: () async => testMain(),
    );
