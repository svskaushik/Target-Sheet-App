import 'equality.dart';

/// Fields: docs/spec/03-data-model.md section 2.
final class Ammunition {
  const Ammunition({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    this.notes = '',
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final String notes;

  /// Nullable fields take a function, so that `() => null` clears them.
  Ammunition copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? Function()? deletedAt,
    String? name,
    String? notes,
  }) => Ammunition(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
    name: name ?? this.name,
    notes: notes ?? this.notes,
  );

  List<Object?> get _fields => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    notes,
  ];

  @override
  bool operator ==(Object other) =>
      other is Ammunition && deepEquals(_fields, other._fields);

  @override
  int get hashCode => deepHash(_fields);

  @override
  String toString() => 'Ammunition($_fields)';
}
