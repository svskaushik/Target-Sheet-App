/// Compares the registry to the face tables in docs/spec/02-domain-rules.md.
library;

import 'dart:io';

import 'package:targetsheet_core/core.dart';
import 'package:test/test.dart';

const _specPath = '../../../docs/spec/02-domain-rules.md';

/// Spec heading to (id prefix, millimetres per table unit).
const _bodies = {
  'NRA UK': ('nrauk', 1.0),
  'ICFRA': ('icfra', 1.0),
  'DCRA': ('dcra', 25.4),
};

/// Face id to diameters in mm: aiming mark, V, 5, 4, 3, 2.
Map<String, List<double>> _specFaces() {
  final text = File(_specPath).readAsStringSync();
  final section = text.substring(
    text.indexOf('### 2.2'),
    text.indexOf('### 2.3'),
  );
  final heading = RegExp(r'^\*\*(NRA UK|ICFRA|DCRA)\*\*, edition `(\d+)`');
  final row = RegExp(r'^\| (\d+[ym](?:, \d+[ym])*) \|(.*)\|\s*$');

  final faces = <String, List<double>>{};
  late (String, double) body;
  late String edition;
  for (final line in section.split('\n').map((l) => l.trimRight())) {
    if (heading.firstMatch(line) case final m?) {
      body = _bodies[m[1]]!;
      edition = m[2]!;
    } else if (row.firstMatch(line) case final m?) {
      final diameters = [
        for (final cell in m[2]!.split('|'))
          double.parse(cell.trim()) * body.$2,
      ];
      for (final distance in m[1]!.split(', ')) {
        faces['${body.$1}-tr-$distance@$edition'] = diameters;
      }
    }
  }
  return faces;
}

void main() {
  test('the registry matches the spec tables', () {
    final spec = _specFaces();
    expect(spec, hasLength(35));
    expect(currentFaces().map((f) => f.id).toSet(), spec.keys.toSet());

    for (final MapEntry(key: id, value: diameters) in spec.entries) {
      final face = faceById(id)!;
      final actual = [face.aimMm, ...face.zones.map((z) => z.diameterMm)];
      expect(actual, hasLength(diameters.length), reason: id);
      for (var i = 0; i < actual.length; i++) {
        expect(actual[i], closeTo(diameters[i], 1e-9), reason: '$id [$i]');
      }
      final distance = face.distance;
      final suffix = distance.unit == DistanceUnit.yd ? 'y' : 'm';
      expect(id, contains('-${distance.value}$suffix@'));
    }
  });
}
