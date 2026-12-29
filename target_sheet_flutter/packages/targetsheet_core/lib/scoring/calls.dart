import '../model/enums.dart';
import '../model/shot.dart';

/// Sets the call and the exclusion that follows from it (02 section 5).
/// The user can still flip [Shot.excludedFromGroup] afterwards.
Shot withCall(Shot s, ShotCall? call) => s.copyWith(
  call: () => call,
  excludedFromGroup: call != null && call != ShotCall.good,
);
