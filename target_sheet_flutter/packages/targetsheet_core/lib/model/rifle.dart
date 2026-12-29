import 'equality.dart';

/// Fields: docs/spec/03-data-model.md section 2.
final class Rifle {
  const Rifle({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    this.clicksPerMoa = 4,
    this.bulletDiameterMm = 7.82,
    this.notes = '',
    this.sortOrder = 0,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final int clicksPerMoa;
  final double bulletDiameterMm;
  final String notes;
  final int sortOrder;

  /// Nullable fields take a function, so that `() => null` clears them.
  Rifle copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? Function()? deletedAt,
    String? name,
    int? clicksPerMoa,
    double? bulletDiameterMm,
    String? notes,
    int? sortOrder,
  }) => Rifle(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
    name: name ?? this.name,
    clicksPerMoa: clicksPerMoa ?? this.clicksPerMoa,
    bulletDiameterMm: bulletDiameterMm ?? this.bulletDiameterMm,
    notes: notes ?? this.notes,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  List<Object?> get _fields => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    clicksPerMoa,
    bulletDiameterMm,
    notes,
    sortOrder,
  ];

  @override
  bool operator ==(Object other) =>
      other is Rifle && deepEquals(_fields, other._fields);

  @override
  int get hashCode => deepHash(_fields);

  @override
  String toString() => 'Rifle($_fields)';
}
