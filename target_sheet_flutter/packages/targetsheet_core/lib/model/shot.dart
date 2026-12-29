import 'enums.dart';
import 'equality.dart';

/// One shot. Fields: docs/spec/03-data-model.md section 2.
final class Shot {
  const Shot({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.seriesId,
    required this.seq,
    required this.kind,
    this.xMm,
    this.yMm,
    this.computedZone,
    this.signalledZone,
    this.windMoa,
    this.elevMoa,
    this.call,
    this.excludedFromGroup = false,
    this.note = '',
    this.importedJson,
  });

  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String seriesId;
  final int seq;
  final ShotKind kind;
  final double? xMm;
  final double? yMm;
  final String? computedZone;
  final String? signalledZone;
  final double? windMoa;
  final double? elevMoa;
  final ShotCall? call;
  final bool excludedFromGroup;
  final String note;
  final String? importedJson;

  /// Nullable fields take a function, so that `() => null` clears them.
  Shot copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? Function()? deletedAt,
    String? seriesId,
    int? seq,
    ShotKind? kind,
    double? Function()? xMm,
    double? Function()? yMm,
    String? Function()? computedZone,
    String? Function()? signalledZone,
    double? Function()? windMoa,
    double? Function()? elevMoa,
    ShotCall? Function()? call,
    bool? excludedFromGroup,
    String? note,
    String? Function()? importedJson,
  }) => Shot(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt == null ? this.deletedAt : deletedAt(),
    seriesId: seriesId ?? this.seriesId,
    seq: seq ?? this.seq,
    kind: kind ?? this.kind,
    xMm: xMm == null ? this.xMm : xMm(),
    yMm: yMm == null ? this.yMm : yMm(),
    computedZone: computedZone == null ? this.computedZone : computedZone(),
    signalledZone: signalledZone == null ? this.signalledZone : signalledZone(),
    windMoa: windMoa == null ? this.windMoa : windMoa(),
    elevMoa: elevMoa == null ? this.elevMoa : elevMoa(),
    call: call == null ? this.call : call(),
    excludedFromGroup: excludedFromGroup ?? this.excludedFromGroup,
    note: note ?? this.note,
    importedJson: importedJson == null ? this.importedJson : importedJson(),
  );

  List<Object?> get _fields => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    seriesId,
    seq,
    kind,
    xMm,
    yMm,
    computedZone,
    signalledZone,
    windMoa,
    elevMoa,
    call,
    excludedFromGroup,
    note,
    importedJson,
  ];

  @override
  bool operator ==(Object other) =>
      other is Shot && deepEquals(_fields, other._fields);

  @override
  int get hashCode => deepHash(_fields);

  @override
  String toString() => 'Shot($_fields)';
}
