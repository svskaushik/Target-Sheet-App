import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  group('Shot', () {
    test('value equality and hashCode', () {
      expect(fullShot(), fullShot());
      expect(fullShot().hashCode, fullShot().hashCode);
      expect(fullShot().copyWith(seq: 1), isNot(fullShot()));
      expect(fullShot().copyWith(note: 'other'), isNot(fullShot()));
    });

    test('copyWith with no arguments changes nothing', () {
      expect(fullShot().copyWith(), fullShot());
    });

    test('copyWith clears every nullable field', () {
      final s = fullShot().copyWith(
        deletedAt: () => null,
        xMm: () => null,
        yMm: () => null,
        computedZone: () => null,
        signalledZone: () => null,
        windMoa: () => null,
        elevMoa: () => null,
        call: () => null,
        importedJson: () => null,
      );
      expect([
        s.deletedAt,
        s.xMm,
        s.yMm,
        s.computedZone,
        s.signalledZone,
        s.windMoa,
        s.elevMoa,
        s.call,
        s.importedJson,
      ], everyElement(isNull));
      expect(s.id, 'shot');
    });

    test('copyWith sets a nullable field', () {
      expect(fullShot().copyWith(windMoa: () => 1.5).windMoa, 1.5);
    });
  });

  group('Series', () {
    test('value equality covers the shot list', () {
      expect(fullSeries(), fullSeries());
      expect(fullSeries().hashCode, fullSeries().hashCode);
      expect(
        fullSeries().copyWith(shots: [fullShot().copyWith(seq: 1)]),
        isNot(fullSeries()),
      );
      expect(fullSeries().copyWith(shots: []), isNot(fullSeries()));
      expect(fullSeries().copyWith(updatedAt: later), isNot(fullSeries()));
    });

    test('copyWith with no arguments changes nothing', () {
      expect(fullSeries().copyWith(), fullSeries());
    });

    test('copyWith clears every nullable field', () {
      final s = fullSeries().copyWith(
        deletedAt: () => null,
        conversion: () => null,
        rifleId: () => null,
        ammunitionId: () => null,
        currentWindMoa: () => null,
        currentElevMoa: () => null,
        eventId: () => null,
        eventStageId: () => null,
      );
      expect([
        s.deletedAt,
        s.conversion,
        s.rifleId,
        s.ammunitionId,
        s.currentWindMoa,
        s.currentElevMoa,
        s.eventId,
        s.eventStageId,
      ], everyElement(isNull));
      expect(s.shots, [fullShot()]);
    });

    test('shots cannot be changed in place', () {
      final source = [fullShot()];
      final s = fullSeries().copyWith(shots: source);
      source.clear();
      expect(s.shots, hasLength(1));
      expect(() => s.shots.add(fullShot()), throwsUnsupportedError);
    });
  });
}
