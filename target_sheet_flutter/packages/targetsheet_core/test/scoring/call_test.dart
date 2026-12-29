import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

import '../model/fixtures.dart';

void main() {
  final shot = Shot(
    id: 'a',
    createdAt: t,
    updatedAt: t,
    seriesId: 'series',
    seq: 0,
    kind: ShotKind.scoring,
  );

  // 02 section 5.
  test('a bad or off call excludes the shot', () {
    for (final call in [
      ShotCall.high,
      ShotCall.low,
      ShotCall.left,
      ShotCall.right,
      ShotCall.bad,
    ]) {
      final called = withCall(shot, call);
      expect(called.call, call);
      expect(called.excludedFromGroup, isTrue, reason: call.name);
    }
  });

  test('a good or cleared call includes the shot again', () {
    final excluded = withCall(shot, ShotCall.bad);
    expect(withCall(excluded, ShotCall.good).excludedFromGroup, isFalse);
    final cleared = withCall(excluded, null);
    expect(cleared.call, isNull);
    expect(cleared.excludedFromGroup, isFalse);
  });
}
