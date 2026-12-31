import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Puts Android's back, home and recents buttons away, leaving the clock. A
/// swipe from the edge brings them back for a moment.
Future<void> hideNavigationBar() async {
  if (defaultTargetPlatform != TargetPlatform.android) return;
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top],
  );
}
