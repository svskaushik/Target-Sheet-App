import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';

/// Only the CI images are kept. They are made by the update-goldens workflow and
/// compared on Linux only, as other platforms render edges differently
/// (docs/spec/05-architecture.md section 6).
Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    AlchemistConfig.runWithConfig(
      config: AlchemistConfig(
        platformGoldensConfig: const PlatformGoldensConfig(enabled: false),
        ciGoldensConfig: CiGoldensConfig(enabled: Platform.isLinux),
      ),
      run: () async => testMain(),
    );
