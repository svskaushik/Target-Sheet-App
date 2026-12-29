import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Colours and line weights of the target drawing (docs/spec/04-ux.md
/// section 11).
@immutable
final class TargetStyle {
  const TargetStyle({
    required this.backdrop,
    required this.paper,
    required this.ink,
    required this.lineOnInk,
    required this.grid,
    required this.shot,
    required this.sighter,
    required this.onMark,
    required this.accent,
    required this.lineWidth,
  });

  static const standard = TargetStyle(
    backdrop: Color(0xFFE6DFCF),
    paper: Color(0xFFF7F2E8),
    ink: Color(0xFF1A1A1A),
    lineOnInk: Color(0xFFF7F2E8),
    grid: Color(0xFF8A857C),
    shot: Color(0xFFA61B1B),
    sighter: Color(0xFF455A64),
    onMark: Color(0xFFFFFFFF),
    accent: Color(0xFFEF9F27),
    lineWidth: 1,
  );

  /// Black on white with thicker lines. The grid grey is 4.5:1 on white.
  static const sunlight = TargetStyle(
    backdrop: Color(0xFFFFFFFF),
    paper: Color(0xFFFFFFFF),
    ink: Color(0xFF000000),
    lineOnInk: Color(0xFFFFFFFF),
    grid: Color(0xFF767676),
    shot: Color(0xFFA61B1B),
    sighter: Color(0xFF37474F),
    onMark: Color(0xFFFFFFFF),
    accent: Color(0xFFEF9F27),
    lineWidth: 2,
  );

  final Color backdrop, paper, ink, lineOnInk, grid;
  final Color shot, sighter, onMark, accent;
  final double lineWidth;
}
