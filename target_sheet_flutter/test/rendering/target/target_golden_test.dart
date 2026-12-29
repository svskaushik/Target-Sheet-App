import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/widgets.dart';
import 'package:target_sheet/rendering/target/target_style.dart';
import 'package:target_sheet/rendering/target/target_view.dart';
import 'package:target_sheet/rendering/target/view_controller.dart';
import 'package:target_sheet/rendering/target/view_transform.dart';
import 'package:targetsheet_core/core.dart';

import 'fixtures.dart';

const _size = Size(390, 390);

/// The images are made on Linux CI and compared there only, as other platforms
/// render edges differently (docs/spec/05-architecture.md section 6).
final _skip = !Platform.isLinux;

GoldenTestScenario _scenario(String name, Widget child) =>
    GoldenTestScenario(name: name, child: child);

Widget _target(
  Series s, {
  ViewTransform? transform,
  TargetStyle style = TargetStyle.standard,
  ModelPoint? crosshair,
}) {
  final target = faceById(s.faceId)!;
  return SizedBox.fromSize(
    size: _size,
    child: TargetView(
      face: target,
      series: s,
      transform: transform ?? ViewTransform.fit(_size, target),
      style: style,
      crosshair: crosshair,
    ),
  );
}

List<Widget> _bodies(int yards) => [
  for (final id in [
    'nrauk-tr-${yards}y@2025',
    'icfra-tr-${yards}y@2024',
    'dcra-tr-${yards}y@2024',
  ])
    _scenario(id, _target(twoAndTen(face(id)))),
];

void main() {
  goldenTest(
    'each body',
    fileName: 'target_bodies',
    skip: _skip,
    builder: () => GoldenTestGroup(columns: 3, children: _bodies(600)),
  );

  goldenTest(
    'long range, where the 2 ring runs off the frame',
    fileName: 'target_long_range',
    skip: _skip,
    builder: () => GoldenTestGroup(columns: 3, children: _bodies(1000)),
  );

  goldenTest(
    'crowded group, fit, zoomed and sunlight',
    fileName: 'target_crowded',
    skip: _skip,
    builder: () {
      final target = face('icfra-tr-600y@2024');
      final s = twoAndTen(target, spread: 0.5);
      final zoomed = ViewController()
        ..zoomAt(_size.center(Offset.zero), 4, _size, target);
      final transform = zoomed.transform(_size, target);
      return GoldenTestGroup(
        columns: 3,
        children: [
          _scenario('fit', _target(s)),
          _scenario(
            'zoom 4 with crosshair',
            _target(
              s,
              transform: transform,
              crosshair: ModelPoint(target.distance.mmPerMoa, 0),
            ),
          ),
          _scenario('sunlight', _target(s, style: TargetStyle.sunlight)),
        ],
      );
    },
  );

  goldenTest(
    'magnifier and thumbnail',
    fileName: 'target_magnifier_thumbnail',
    skip: _skip,
    builder: () {
      final target = face('icfra-tr-600y@2024');
      final s = twoAndTen(target, spread: 0.5);
      final transform = ViewTransform.fit(_size, target);
      return GoldenTestGroup(
        columns: 2,
        children: [
          _scenario(
            'magnifier',
            TargetMagnifier(
              face: target,
              series: s,
              transform: transform,
              point: ModelPoint(target.distance.mmPerMoa * 0.2, 0),
            ),
          ),
          _scenario(
            'thumbnail',
            TargetThumbnail(face: target, series: s, size: 56),
          ),
        ],
      );
    },
  );
}
