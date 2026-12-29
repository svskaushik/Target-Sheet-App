import '../geometry/distance.dart';
import 'equality.dart';

/// A saved sight setting. Fields: docs/spec/03-data-model.md section 2.
final class SightRecord {
  const SightRecord({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.rifleId,
    this.ammunitionId,
    required this.distanceValue,
    required this.distanceUnit,
    required this.elevationMoa,
    this.windZeroMoa = 0,
    this.aperture = '',
    this.note = '',
    this.sourceSeriesId,
    required this.recordedAt,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String rifleId;
  final String? ammunitionId;
  final int distanceValue;
  final DistanceUnit distanceUnit;
  final double elevationMoa;
  final double windZeroMoa;
  final String aperture;
  final String note;
  final String? sourceSeriesId;
  final DateTime recordedAt;

  /// Nullable fields take a function, so that `() => null` clears them.
  SightRecord copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? Function()? deletedAt,
    String? rifleId,
    String? Function()? ammunitionId,
    int? distanceValue,
    DistanceUnit? distanceUnit,
    double? elevationMoa,
    double? windZeroMoa,
    String? aperture,
    String? note,
    String? Function()? sourceSeriesId,
    DateTime? recordedAt,
  }) => SightRecord(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
    rifleId: rifleId ?? this.rifleId,
    ammunitionId: ammunitionId == null ? this.ammunitionId : ammunitionId(),
    distanceValue: distanceValue ?? this.distanceValue,
    distanceUnit: distanceUnit ?? this.distanceUnit,
    elevationMoa: elevationMoa ?? this.elevationMoa,
    windZeroMoa: windZeroMoa ?? this.windZeroMoa,
    aperture: aperture ?? this.aperture,
    note: note ?? this.note,
    sourceSeriesId: sourceSeriesId == null
        ? this.sourceSeriesId
        : sourceSeriesId(),
    recordedAt: recordedAt ?? this.recordedAt,
  );

  List<Object?> get _fields => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    rifleId,
    ammunitionId,
    distanceValue,
    distanceUnit,
    elevationMoa,
    windZeroMoa,
    aperture,
    note,
    sourceSeriesId,
    recordedAt,
  ];

  @override
  bool operator ==(Object other) =>
      other is SightRecord && deepEquals(_fields, other._fields);

  @override
  int get hashCode => deepHash(_fields);

  @override
  String toString() => 'SightRecord($_fields)';
}
