import '../faces/target_face.dart';
import '../geometry/distance.dart';
import 'enums.dart';
import 'equality.dart';
import 'shot.dart';

/// A series and its shots. Fields: docs/spec/03-data-model.md section 2.
final class Series {
  Series({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.status,
    required this.entryMode,
    required this.shotAt,
    required this.faceId,
    required this.faceLabel,
    required this.distanceValue,
    required this.distanceUnit,
    required this.targetSystem,
    required this.gaugeMm,
    required this.clicksPerMoa,
    required this.convertibleSighters,
    required this.countingShots,
    this.conversion,
    this.sightersDone = false,
    this.rifleId,
    this.ammunitionId,
    this.currentWindMoa,
    this.currentElevMoa,
    this.aperture = '',
    this.location = '',
    this.targetNumber = '',
    this.title = '',
    this.notes = '',
    this.conditionsJson = '{"v":1}',
    this.eventId,
    this.eventStageId,
    List<Shot> shots = const [],
  }) : shots = List.unmodifiable(shots);

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final SeriesStatus status;
  final EntryMode entryMode;
  final DateTime shotAt;
  final String faceId;
  final String faceLabel;
  final int distanceValue;
  final DistanceUnit distanceUnit;
  final TargetSystem targetSystem;
  final double gaugeMm;
  final int clicksPerMoa;
  final int convertibleSighters;
  final int countingShots;
  final Conversion? conversion;
  final bool sightersDone;
  final String? rifleId;
  final String? ammunitionId;
  final double? currentWindMoa;
  final double? currentElevMoa;
  final String aperture;
  final String location;
  final String targetNumber;
  final String title;
  final String notes;
  final String conditionsJson;
  final String? eventId;
  final String? eventStageId;
  final List<Shot> shots;

  /// Nullable fields take a function, so that `() => null` clears them.
  Series copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? Function()? deletedAt,
    SeriesStatus? status,
    EntryMode? entryMode,
    DateTime? shotAt,
    String? faceId,
    String? faceLabel,
    int? distanceValue,
    DistanceUnit? distanceUnit,
    TargetSystem? targetSystem,
    double? gaugeMm,
    int? clicksPerMoa,
    int? convertibleSighters,
    int? countingShots,
    Conversion? Function()? conversion,
    bool? sightersDone,
    String? Function()? rifleId,
    String? Function()? ammunitionId,
    double? Function()? currentWindMoa,
    double? Function()? currentElevMoa,
    String? aperture,
    String? location,
    String? targetNumber,
    String? title,
    String? notes,
    String? conditionsJson,
    String? Function()? eventId,
    String? Function()? eventStageId,
    List<Shot>? shots,
  }) => Series(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
    status: status ?? this.status,
    entryMode: entryMode ?? this.entryMode,
    shotAt: shotAt ?? this.shotAt,
    faceId: faceId ?? this.faceId,
    faceLabel: faceLabel ?? this.faceLabel,
    distanceValue: distanceValue ?? this.distanceValue,
    distanceUnit: distanceUnit ?? this.distanceUnit,
    targetSystem: targetSystem ?? this.targetSystem,
    gaugeMm: gaugeMm ?? this.gaugeMm,
    clicksPerMoa: clicksPerMoa ?? this.clicksPerMoa,
    convertibleSighters: convertibleSighters ?? this.convertibleSighters,
    countingShots: countingShots ?? this.countingShots,
    conversion: conversion == null ? this.conversion : conversion(),
    sightersDone: sightersDone ?? this.sightersDone,
    rifleId: rifleId == null ? this.rifleId : rifleId(),
    ammunitionId: ammunitionId == null ? this.ammunitionId : ammunitionId(),
    currentWindMoa: currentWindMoa == null
        ? this.currentWindMoa
        : currentWindMoa(),
    currentElevMoa: currentElevMoa == null
        ? this.currentElevMoa
        : currentElevMoa(),
    aperture: aperture ?? this.aperture,
    location: location ?? this.location,
    targetNumber: targetNumber ?? this.targetNumber,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    conditionsJson: conditionsJson ?? this.conditionsJson,
    eventId: eventId == null ? this.eventId : eventId(),
    eventStageId: eventStageId == null ? this.eventStageId : eventStageId(),
    shots: shots ?? this.shots,
  );

  List<Object?> get _fields => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    status,
    entryMode,
    shotAt,
    faceId,
    faceLabel,
    distanceValue,
    distanceUnit,
    targetSystem,
    gaugeMm,
    clicksPerMoa,
    convertibleSighters,
    countingShots,
    conversion,
    sightersDone,
    rifleId,
    ammunitionId,
    currentWindMoa,
    currentElevMoa,
    aperture,
    location,
    targetNumber,
    title,
    notes,
    conditionsJson,
    eventId,
    eventStageId,
    shots,
  ];

  @override
  bool operator ==(Object other) =>
      other is Series && deepEquals(_fields, other._fields);

  @override
  int get hashCode => deepHash(_fields);

  @override
  String toString() => 'Series($_fields)';
}
