import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  // Defaults from docs/spec/03-data-model.md section 2.
  test('Rifle defaults', () {
    final r = fullRifle();
    expect(r.clicksPerMoa, 4);
    expect(r.bulletDiameterMm, 7.82);
    expect(r.sortOrder, 0);
  });

  test('SightRecord wind zero defaults to 0', () {
    expect(fullSightRecord().windZeroMoa, 0);
  });

  test('value equality', () {
    expect(fullRifle(), fullRifle());
    expect(fullRifle().hashCode, fullRifle().hashCode);
    expect(fullRifle().copyWith(sortOrder: 1), isNot(fullRifle()));
    expect(fullAmmunition(), fullAmmunition());
    expect(fullAmmunition().hashCode, fullAmmunition().hashCode);
    expect(fullAmmunition().copyWith(name: 'x'), isNot(fullAmmunition()));
    expect(fullSightRecord(), fullSightRecord());
    expect(fullSightRecord().hashCode, fullSightRecord().hashCode);
    expect(
      fullSightRecord().copyWith(elevationMoa: 1),
      isNot(fullSightRecord()),
    );
  });

  test('copyWith clears nullable fields', () {
    expect(fullRifle().copyWith(deletedAt: () => null).deletedAt, isNull);
    expect(fullAmmunition().copyWith(deletedAt: () => null).deletedAt, isNull);
    final r = fullSightRecord().copyWith(
      deletedAt: () => null,
      ammunitionId: () => null,
      sourceSeriesId: () => null,
    );
    expect([
      r.deletedAt,
      r.ammunitionId,
      r.sourceSeriesId,
    ], everyElement(isNull));
    expect(fullSightRecord().copyWith(), fullSightRecord());
  });
}
