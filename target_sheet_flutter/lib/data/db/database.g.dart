// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $RiflesTable extends Rifles with TableInfo<$RiflesTable, RifleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RiflesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deletedAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clicksPerMoaMeta = const VerificationMeta(
    'clicksPerMoa',
  );
  @override
  late final GeneratedColumn<int> clicksPerMoa = GeneratedColumn<int>(
    'clicksPerMoa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(4),
  );
  static const VerificationMeta _bulletDiameterMmMeta = const VerificationMeta(
    'bulletDiameterMm',
  );
  @override
  late final GeneratedColumn<double> bulletDiameterMm = GeneratedColumn<double>(
    'bulletDiameterMm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(7.82),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sortOrder',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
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
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rifles';
  @override
  VerificationContext validateIntegrity(
    Insertable<RifleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deletedAt')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deletedAt']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('clicksPerMoa')) {
      context.handle(
        _clicksPerMoaMeta,
        clicksPerMoa.isAcceptableOrUnknown(
          data['clicksPerMoa']!,
          _clicksPerMoaMeta,
        ),
      );
    }
    if (data.containsKey('bulletDiameterMm')) {
      context.handle(
        _bulletDiameterMmMeta,
        bulletDiameterMm.isAcceptableOrUnknown(
          data['bulletDiameterMm']!,
          _bulletDiameterMmMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('sortOrder')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sortOrder']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RifleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RifleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deletedAt'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      clicksPerMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clicksPerMoa'],
      )!,
      bulletDiameterMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bulletDiameterMm'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sortOrder'],
      )!,
    );
  }

  @override
  $RiflesTable createAlias(String alias) {
    return $RiflesTable(attachedDatabase, alias);
  }
}

class RifleRow extends DataClass implements Insertable<RifleRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String name;
  final int clicksPerMoa;
  final double bulletDiameterMm;
  final String notes;
  final int sortOrder;
  const RifleRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.clicksPerMoa,
    required this.bulletDiameterMm,
    required this.notes,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['createdAt'] = Variable<int>(createdAt);
    map['updatedAt'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deletedAt'] = Variable<int>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    map['clicksPerMoa'] = Variable<int>(clicksPerMoa);
    map['bulletDiameterMm'] = Variable<double>(bulletDiameterMm);
    map['notes'] = Variable<String>(notes);
    map['sortOrder'] = Variable<int>(sortOrder);
    return map;
  }

  RiflesCompanion toCompanion(bool nullToAbsent) {
    return RiflesCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      clicksPerMoa: Value(clicksPerMoa),
      bulletDiameterMm: Value(bulletDiameterMm),
      notes: Value(notes),
      sortOrder: Value(sortOrder),
    );
  }

  factory RifleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RifleRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      clicksPerMoa: serializer.fromJson<int>(json['clicksPerMoa']),
      bulletDiameterMm: serializer.fromJson<double>(json['bulletDiameterMm']),
      notes: serializer.fromJson<String>(json['notes']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'clicksPerMoa': serializer.toJson<int>(clicksPerMoa),
      'bulletDiameterMm': serializer.toJson<double>(bulletDiameterMm),
      'notes': serializer.toJson<String>(notes),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  RifleRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? name,
    int? clicksPerMoa,
    double? bulletDiameterMm,
    String? notes,
    int? sortOrder,
  }) => RifleRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    clicksPerMoa: clicksPerMoa ?? this.clicksPerMoa,
    bulletDiameterMm: bulletDiameterMm ?? this.bulletDiameterMm,
    notes: notes ?? this.notes,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  RifleRow copyWithCompanion(RiflesCompanion data) {
    return RifleRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      clicksPerMoa: data.clicksPerMoa.present
          ? data.clicksPerMoa.value
          : this.clicksPerMoa,
      bulletDiameterMm: data.bulletDiameterMm.present
          ? data.bulletDiameterMm.value
          : this.bulletDiameterMm,
      notes: data.notes.present ? data.notes.value : this.notes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RifleRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('clicksPerMoa: $clicksPerMoa, ')
          ..write('bulletDiameterMm: $bulletDiameterMm, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    clicksPerMoa,
    bulletDiameterMm,
    notes,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RifleRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.clicksPerMoa == this.clicksPerMoa &&
          other.bulletDiameterMm == this.bulletDiameterMm &&
          other.notes == this.notes &&
          other.sortOrder == this.sortOrder);
}

class RiflesCompanion extends UpdateCompanion<RifleRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<int> clicksPerMoa;
  final Value<double> bulletDiameterMm;
  final Value<String> notes;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const RiflesCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.clicksPerMoa = const Value.absent(),
    this.bulletDiameterMm = const Value.absent(),
    this.notes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RiflesCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String name,
    this.clicksPerMoa = const Value.absent(),
    this.bulletDiameterMm = const Value.absent(),
    required String notes,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       notes = Value(notes),
       sortOrder = Value(sortOrder);
  static Insertable<RifleRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<int>? clicksPerMoa,
    Expression<double>? bulletDiameterMm,
    Expression<String>? notes,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (deletedAt != null) 'deletedAt': deletedAt,
      if (name != null) 'name': name,
      if (clicksPerMoa != null) 'clicksPerMoa': clicksPerMoa,
      if (bulletDiameterMm != null) 'bulletDiameterMm': bulletDiameterMm,
      if (notes != null) 'notes': notes,
      if (sortOrder != null) 'sortOrder': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RiflesCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<int>? clicksPerMoa,
    Value<double>? bulletDiameterMm,
    Value<String>? notes,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return RiflesCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      clicksPerMoa: clicksPerMoa ?? this.clicksPerMoa,
      bulletDiameterMm: bulletDiameterMm ?? this.bulletDiameterMm,
      notes: notes ?? this.notes,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deletedAt'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (clicksPerMoa.present) {
      map['clicksPerMoa'] = Variable<int>(clicksPerMoa.value);
    }
    if (bulletDiameterMm.present) {
      map['bulletDiameterMm'] = Variable<double>(bulletDiameterMm.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (sortOrder.present) {
      map['sortOrder'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RiflesCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('clicksPerMoa: $clicksPerMoa, ')
          ..write('bulletDiameterMm: $bulletDiameterMm, ')
          ..write('notes: $notes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AmmunitionTableTable extends AmmunitionTable
    with TableInfo<$AmmunitionTableTable, AmmunitionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AmmunitionTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deletedAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ammunition';
  @override
  VerificationContext validateIntegrity(
    Insertable<AmmunitionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deletedAt')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deletedAt']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AmmunitionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AmmunitionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deletedAt'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
    );
  }

  @override
  $AmmunitionTableTable createAlias(String alias) {
    return $AmmunitionTableTable(attachedDatabase, alias);
  }
}

class AmmunitionRow extends DataClass implements Insertable<AmmunitionRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String name;
  final String notes;
  const AmmunitionRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    required this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['createdAt'] = Variable<int>(createdAt);
    map['updatedAt'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deletedAt'] = Variable<int>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    map['notes'] = Variable<String>(notes);
    return map;
  }

  AmmunitionTableCompanion toCompanion(bool nullToAbsent) {
    return AmmunitionTableCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      notes: Value(notes),
    );
  }

  factory AmmunitionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AmmunitionRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String>(notes),
    };
  }

  AmmunitionRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? name,
    String? notes,
  }) => AmmunitionRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    notes: notes ?? this.notes,
  );
  AmmunitionRow copyWithCompanion(AmmunitionTableCompanion data) {
    return AmmunitionRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AmmunitionRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, deletedAt, name, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AmmunitionRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.notes == this.notes);
}

class AmmunitionTableCompanion extends UpdateCompanion<AmmunitionRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> name;
  final Value<String> notes;
  final Value<int> rowid;
  const AmmunitionTableCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AmmunitionTableCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String name,
    required String notes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       name = Value(name),
       notes = Value(notes);
  static Insertable<AmmunitionRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (deletedAt != null) 'deletedAt': deletedAt,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AmmunitionTableCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? name,
    Value<String>? notes,
    Value<int>? rowid,
  }) {
    return AmmunitionTableCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deletedAt'] = Variable<int>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AmmunitionTableCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeriesTableTable extends SeriesTable
    with TableInfo<$SeriesTableTable, SeriesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deletedAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SeriesStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SeriesStatus>($SeriesTableTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<EntryMode, String> entryMode =
      GeneratedColumn<String>(
        'entryMode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryMode>($SeriesTableTable.$converterentryMode);
  static const VerificationMeta _shotAtMeta = const VerificationMeta('shotAt');
  @override
  late final GeneratedColumn<int> shotAt = GeneratedColumn<int>(
    'shotAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _faceIdMeta = const VerificationMeta('faceId');
  @override
  late final GeneratedColumn<String> faceId = GeneratedColumn<String>(
    'faceId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _faceLabelMeta = const VerificationMeta(
    'faceLabel',
  );
  @override
  late final GeneratedColumn<String> faceLabel = GeneratedColumn<String>(
    'faceLabel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceValueMeta = const VerificationMeta(
    'distanceValue',
  );
  @override
  late final GeneratedColumn<int> distanceValue = GeneratedColumn<int>(
    'distanceValue',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DistanceUnit, String>
  distanceUnit = GeneratedColumn<String>(
    'distanceUnit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DistanceUnit>($SeriesTableTable.$converterdistanceUnit);
  @override
  late final GeneratedColumnWithTypeConverter<TargetSystem, String>
  targetSystem = GeneratedColumn<String>(
    'targetSystem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TargetSystem>($SeriesTableTable.$convertertargetSystem);
  static const VerificationMeta _gaugeMmMeta = const VerificationMeta(
    'gaugeMm',
  );
  @override
  late final GeneratedColumn<double> gaugeMm = GeneratedColumn<double>(
    'gaugeMm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clicksPerMoaMeta = const VerificationMeta(
    'clicksPerMoa',
  );
  @override
  late final GeneratedColumn<int> clicksPerMoa = GeneratedColumn<int>(
    'clicksPerMoa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _convertibleSightersMeta =
      const VerificationMeta('convertibleSighters');
  @override
  late final GeneratedColumn<int> convertibleSighters = GeneratedColumn<int>(
    'convertibleSighters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countingShotsMeta = const VerificationMeta(
    'countingShots',
  );
  @override
  late final GeneratedColumn<int> countingShots = GeneratedColumn<int>(
    'countingShots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Conversion?, String> conversion =
      GeneratedColumn<String>(
        'conversion',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Conversion?>($SeriesTableTable.$converterconversionn);
  static const VerificationMeta _sightersDoneMeta = const VerificationMeta(
    'sightersDone',
  );
  @override
  late final GeneratedColumn<bool> sightersDone = GeneratedColumn<bool>(
    'sightersDone',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sightersDone" IN (0, 1))',
    ),
  );
  static const VerificationMeta _rifleIdMeta = const VerificationMeta(
    'rifleId',
  );
  @override
  late final GeneratedColumn<String> rifleId = GeneratedColumn<String>(
    'rifleId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rifles (id)',
    ),
  );
  static const VerificationMeta _ammunitionIdMeta = const VerificationMeta(
    'ammunitionId',
  );
  @override
  late final GeneratedColumn<String> ammunitionId = GeneratedColumn<String>(
    'ammunitionId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ammunition (id)',
    ),
  );
  static const VerificationMeta _currentWindMoaMeta = const VerificationMeta(
    'currentWindMoa',
  );
  @override
  late final GeneratedColumn<double> currentWindMoa = GeneratedColumn<double>(
    'currentWindMoa',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currentElevMoaMeta = const VerificationMeta(
    'currentElevMoa',
  );
  @override
  late final GeneratedColumn<double> currentElevMoa = GeneratedColumn<double>(
    'currentElevMoa',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apertureMeta = const VerificationMeta(
    'aperture',
  );
  @override
  late final GeneratedColumn<String> aperture = GeneratedColumn<String>(
    'aperture',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetNumberMeta = const VerificationMeta(
    'targetNumber',
  );
  @override
  late final GeneratedColumn<String> targetNumber = GeneratedColumn<String>(
    'targetNumber',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conditionsJsonMeta = const VerificationMeta(
    'conditionsJson',
  );
  @override
  late final GeneratedColumn<String> conditionsJson = GeneratedColumn<String>(
    'conditionsJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'eventId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventStageIdMeta = const VerificationMeta(
    'eventStageId',
  );
  @override
  late final GeneratedColumn<String> eventStageId = GeneratedColumn<String>(
    'eventStageId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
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
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'series';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeriesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deletedAt')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deletedAt']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('shotAt')) {
      context.handle(
        _shotAtMeta,
        shotAt.isAcceptableOrUnknown(data['shotAt']!, _shotAtMeta),
      );
    } else if (isInserting) {
      context.missing(_shotAtMeta);
    }
    if (data.containsKey('faceId')) {
      context.handle(
        _faceIdMeta,
        faceId.isAcceptableOrUnknown(data['faceId']!, _faceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_faceIdMeta);
    }
    if (data.containsKey('faceLabel')) {
      context.handle(
        _faceLabelMeta,
        faceLabel.isAcceptableOrUnknown(data['faceLabel']!, _faceLabelMeta),
      );
    } else if (isInserting) {
      context.missing(_faceLabelMeta);
    }
    if (data.containsKey('distanceValue')) {
      context.handle(
        _distanceValueMeta,
        distanceValue.isAcceptableOrUnknown(
          data['distanceValue']!,
          _distanceValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceValueMeta);
    }
    if (data.containsKey('gaugeMm')) {
      context.handle(
        _gaugeMmMeta,
        gaugeMm.isAcceptableOrUnknown(data['gaugeMm']!, _gaugeMmMeta),
      );
    } else if (isInserting) {
      context.missing(_gaugeMmMeta);
    }
    if (data.containsKey('clicksPerMoa')) {
      context.handle(
        _clicksPerMoaMeta,
        clicksPerMoa.isAcceptableOrUnknown(
          data['clicksPerMoa']!,
          _clicksPerMoaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clicksPerMoaMeta);
    }
    if (data.containsKey('convertibleSighters')) {
      context.handle(
        _convertibleSightersMeta,
        convertibleSighters.isAcceptableOrUnknown(
          data['convertibleSighters']!,
          _convertibleSightersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_convertibleSightersMeta);
    }
    if (data.containsKey('countingShots')) {
      context.handle(
        _countingShotsMeta,
        countingShots.isAcceptableOrUnknown(
          data['countingShots']!,
          _countingShotsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countingShotsMeta);
    }
    if (data.containsKey('sightersDone')) {
      context.handle(
        _sightersDoneMeta,
        sightersDone.isAcceptableOrUnknown(
          data['sightersDone']!,
          _sightersDoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sightersDoneMeta);
    }
    if (data.containsKey('rifleId')) {
      context.handle(
        _rifleIdMeta,
        rifleId.isAcceptableOrUnknown(data['rifleId']!, _rifleIdMeta),
      );
    }
    if (data.containsKey('ammunitionId')) {
      context.handle(
        _ammunitionIdMeta,
        ammunitionId.isAcceptableOrUnknown(
          data['ammunitionId']!,
          _ammunitionIdMeta,
        ),
      );
    }
    if (data.containsKey('currentWindMoa')) {
      context.handle(
        _currentWindMoaMeta,
        currentWindMoa.isAcceptableOrUnknown(
          data['currentWindMoa']!,
          _currentWindMoaMeta,
        ),
      );
    }
    if (data.containsKey('currentElevMoa')) {
      context.handle(
        _currentElevMoaMeta,
        currentElevMoa.isAcceptableOrUnknown(
          data['currentElevMoa']!,
          _currentElevMoaMeta,
        ),
      );
    }
    if (data.containsKey('aperture')) {
      context.handle(
        _apertureMeta,
        aperture.isAcceptableOrUnknown(data['aperture']!, _apertureMeta),
      );
    } else if (isInserting) {
      context.missing(_apertureMeta);
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('targetNumber')) {
      context.handle(
        _targetNumberMeta,
        targetNumber.isAcceptableOrUnknown(
          data['targetNumber']!,
          _targetNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetNumberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    } else if (isInserting) {
      context.missing(_notesMeta);
    }
    if (data.containsKey('conditionsJson')) {
      context.handle(
        _conditionsJsonMeta,
        conditionsJson.isAcceptableOrUnknown(
          data['conditionsJson']!,
          _conditionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conditionsJsonMeta);
    }
    if (data.containsKey('eventId')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['eventId']!, _eventIdMeta),
      );
    }
    if (data.containsKey('eventStageId')) {
      context.handle(
        _eventStageIdMeta,
        eventStageId.isAcceptableOrUnknown(
          data['eventStageId']!,
          _eventStageIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SeriesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeriesRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deletedAt'],
      ),
      status: $SeriesTableTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      entryMode: $SeriesTableTable.$converterentryMode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}entryMode'],
        )!,
      ),
      shotAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shotAt'],
      )!,
      faceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}faceId'],
      )!,
      faceLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}faceLabel'],
      )!,
      distanceValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distanceValue'],
      )!,
      distanceUnit: $SeriesTableTable.$converterdistanceUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}distanceUnit'],
        )!,
      ),
      targetSystem: $SeriesTableTable.$convertertargetSystem.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}targetSystem'],
        )!,
      ),
      gaugeMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}gaugeMm'],
      )!,
      clicksPerMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clicksPerMoa'],
      )!,
      convertibleSighters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}convertibleSighters'],
      )!,
      countingShots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}countingShots'],
      )!,
      conversion: $SeriesTableTable.$converterconversionn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}conversion'],
        ),
      ),
      sightersDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sightersDone'],
      )!,
      rifleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rifleId'],
      ),
      ammunitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ammunitionId'],
      ),
      currentWindMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}currentWindMoa'],
      ),
      currentElevMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}currentElevMoa'],
      ),
      aperture: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aperture'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      targetNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}targetNumber'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      conditionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conditionsJson'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eventId'],
      ),
      eventStageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}eventStageId'],
      ),
    );
  }

  @override
  $SeriesTableTable createAlias(String alias) {
    return $SeriesTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SeriesStatus, String, String> $converterstatus =
      const EnumNameConverter<SeriesStatus>(SeriesStatus.values);
  static JsonTypeConverter2<EntryMode, String, String> $converterentryMode =
      const EnumNameConverter<EntryMode>(EntryMode.values);
  static JsonTypeConverter2<DistanceUnit, String, String>
  $converterdistanceUnit = const EnumNameConverter<DistanceUnit>(
    DistanceUnit.values,
  );
  static JsonTypeConverter2<TargetSystem, String, String>
  $convertertargetSystem = const EnumNameConverter<TargetSystem>(
    TargetSystem.values,
  );
  static JsonTypeConverter2<Conversion, String, String> $converterconversion =
      const EnumNameConverter<Conversion>(Conversion.values);
  static JsonTypeConverter2<Conversion?, String?, String?>
  $converterconversionn = JsonTypeConverter2.asNullable($converterconversion);
}

class SeriesRow extends DataClass implements Insertable<SeriesRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final SeriesStatus status;
  final EntryMode entryMode;
  final int shotAt;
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
  const SeriesRow({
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
    required this.sightersDone,
    this.rifleId,
    this.ammunitionId,
    this.currentWindMoa,
    this.currentElevMoa,
    required this.aperture,
    required this.location,
    required this.targetNumber,
    required this.title,
    required this.notes,
    required this.conditionsJson,
    this.eventId,
    this.eventStageId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['createdAt'] = Variable<int>(createdAt);
    map['updatedAt'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deletedAt'] = Variable<int>(deletedAt);
    }
    {
      map['status'] = Variable<String>(
        $SeriesTableTable.$converterstatus.toSql(status),
      );
    }
    {
      map['entryMode'] = Variable<String>(
        $SeriesTableTable.$converterentryMode.toSql(entryMode),
      );
    }
    map['shotAt'] = Variable<int>(shotAt);
    map['faceId'] = Variable<String>(faceId);
    map['faceLabel'] = Variable<String>(faceLabel);
    map['distanceValue'] = Variable<int>(distanceValue);
    {
      map['distanceUnit'] = Variable<String>(
        $SeriesTableTable.$converterdistanceUnit.toSql(distanceUnit),
      );
    }
    {
      map['targetSystem'] = Variable<String>(
        $SeriesTableTable.$convertertargetSystem.toSql(targetSystem),
      );
    }
    map['gaugeMm'] = Variable<double>(gaugeMm);
    map['clicksPerMoa'] = Variable<int>(clicksPerMoa);
    map['convertibleSighters'] = Variable<int>(convertibleSighters);
    map['countingShots'] = Variable<int>(countingShots);
    if (!nullToAbsent || conversion != null) {
      map['conversion'] = Variable<String>(
        $SeriesTableTable.$converterconversionn.toSql(conversion),
      );
    }
    map['sightersDone'] = Variable<bool>(sightersDone);
    if (!nullToAbsent || rifleId != null) {
      map['rifleId'] = Variable<String>(rifleId);
    }
    if (!nullToAbsent || ammunitionId != null) {
      map['ammunitionId'] = Variable<String>(ammunitionId);
    }
    if (!nullToAbsent || currentWindMoa != null) {
      map['currentWindMoa'] = Variable<double>(currentWindMoa);
    }
    if (!nullToAbsent || currentElevMoa != null) {
      map['currentElevMoa'] = Variable<double>(currentElevMoa);
    }
    map['aperture'] = Variable<String>(aperture);
    map['location'] = Variable<String>(location);
    map['targetNumber'] = Variable<String>(targetNumber);
    map['title'] = Variable<String>(title);
    map['notes'] = Variable<String>(notes);
    map['conditionsJson'] = Variable<String>(conditionsJson);
    if (!nullToAbsent || eventId != null) {
      map['eventId'] = Variable<String>(eventId);
    }
    if (!nullToAbsent || eventStageId != null) {
      map['eventStageId'] = Variable<String>(eventStageId);
    }
    return map;
  }

  SeriesTableCompanion toCompanion(bool nullToAbsent) {
    return SeriesTableCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      status: Value(status),
      entryMode: Value(entryMode),
      shotAt: Value(shotAt),
      faceId: Value(faceId),
      faceLabel: Value(faceLabel),
      distanceValue: Value(distanceValue),
      distanceUnit: Value(distanceUnit),
      targetSystem: Value(targetSystem),
      gaugeMm: Value(gaugeMm),
      clicksPerMoa: Value(clicksPerMoa),
      convertibleSighters: Value(convertibleSighters),
      countingShots: Value(countingShots),
      conversion: conversion == null && nullToAbsent
          ? const Value.absent()
          : Value(conversion),
      sightersDone: Value(sightersDone),
      rifleId: rifleId == null && nullToAbsent
          ? const Value.absent()
          : Value(rifleId),
      ammunitionId: ammunitionId == null && nullToAbsent
          ? const Value.absent()
          : Value(ammunitionId),
      currentWindMoa: currentWindMoa == null && nullToAbsent
          ? const Value.absent()
          : Value(currentWindMoa),
      currentElevMoa: currentElevMoa == null && nullToAbsent
          ? const Value.absent()
          : Value(currentElevMoa),
      aperture: Value(aperture),
      location: Value(location),
      targetNumber: Value(targetNumber),
      title: Value(title),
      notes: Value(notes),
      conditionsJson: Value(conditionsJson),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      eventStageId: eventStageId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventStageId),
    );
  }

  factory SeriesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeriesRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      status: $SeriesTableTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      entryMode: $SeriesTableTable.$converterentryMode.fromJson(
        serializer.fromJson<String>(json['entryMode']),
      ),
      shotAt: serializer.fromJson<int>(json['shotAt']),
      faceId: serializer.fromJson<String>(json['faceId']),
      faceLabel: serializer.fromJson<String>(json['faceLabel']),
      distanceValue: serializer.fromJson<int>(json['distanceValue']),
      distanceUnit: $SeriesTableTable.$converterdistanceUnit.fromJson(
        serializer.fromJson<String>(json['distanceUnit']),
      ),
      targetSystem: $SeriesTableTable.$convertertargetSystem.fromJson(
        serializer.fromJson<String>(json['targetSystem']),
      ),
      gaugeMm: serializer.fromJson<double>(json['gaugeMm']),
      clicksPerMoa: serializer.fromJson<int>(json['clicksPerMoa']),
      convertibleSighters: serializer.fromJson<int>(
        json['convertibleSighters'],
      ),
      countingShots: serializer.fromJson<int>(json['countingShots']),
      conversion: $SeriesTableTable.$converterconversionn.fromJson(
        serializer.fromJson<String?>(json['conversion']),
      ),
      sightersDone: serializer.fromJson<bool>(json['sightersDone']),
      rifleId: serializer.fromJson<String?>(json['rifleId']),
      ammunitionId: serializer.fromJson<String?>(json['ammunitionId']),
      currentWindMoa: serializer.fromJson<double?>(json['currentWindMoa']),
      currentElevMoa: serializer.fromJson<double?>(json['currentElevMoa']),
      aperture: serializer.fromJson<String>(json['aperture']),
      location: serializer.fromJson<String>(json['location']),
      targetNumber: serializer.fromJson<String>(json['targetNumber']),
      title: serializer.fromJson<String>(json['title']),
      notes: serializer.fromJson<String>(json['notes']),
      conditionsJson: serializer.fromJson<String>(json['conditionsJson']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      eventStageId: serializer.fromJson<String?>(json['eventStageId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'status': serializer.toJson<String>(
        $SeriesTableTable.$converterstatus.toJson(status),
      ),
      'entryMode': serializer.toJson<String>(
        $SeriesTableTable.$converterentryMode.toJson(entryMode),
      ),
      'shotAt': serializer.toJson<int>(shotAt),
      'faceId': serializer.toJson<String>(faceId),
      'faceLabel': serializer.toJson<String>(faceLabel),
      'distanceValue': serializer.toJson<int>(distanceValue),
      'distanceUnit': serializer.toJson<String>(
        $SeriesTableTable.$converterdistanceUnit.toJson(distanceUnit),
      ),
      'targetSystem': serializer.toJson<String>(
        $SeriesTableTable.$convertertargetSystem.toJson(targetSystem),
      ),
      'gaugeMm': serializer.toJson<double>(gaugeMm),
      'clicksPerMoa': serializer.toJson<int>(clicksPerMoa),
      'convertibleSighters': serializer.toJson<int>(convertibleSighters),
      'countingShots': serializer.toJson<int>(countingShots),
      'conversion': serializer.toJson<String?>(
        $SeriesTableTable.$converterconversionn.toJson(conversion),
      ),
      'sightersDone': serializer.toJson<bool>(sightersDone),
      'rifleId': serializer.toJson<String?>(rifleId),
      'ammunitionId': serializer.toJson<String?>(ammunitionId),
      'currentWindMoa': serializer.toJson<double?>(currentWindMoa),
      'currentElevMoa': serializer.toJson<double?>(currentElevMoa),
      'aperture': serializer.toJson<String>(aperture),
      'location': serializer.toJson<String>(location),
      'targetNumber': serializer.toJson<String>(targetNumber),
      'title': serializer.toJson<String>(title),
      'notes': serializer.toJson<String>(notes),
      'conditionsJson': serializer.toJson<String>(conditionsJson),
      'eventId': serializer.toJson<String?>(eventId),
      'eventStageId': serializer.toJson<String?>(eventStageId),
    };
  }

  SeriesRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    SeriesStatus? status,
    EntryMode? entryMode,
    int? shotAt,
    String? faceId,
    String? faceLabel,
    int? distanceValue,
    DistanceUnit? distanceUnit,
    TargetSystem? targetSystem,
    double? gaugeMm,
    int? clicksPerMoa,
    int? convertibleSighters,
    int? countingShots,
    Value<Conversion?> conversion = const Value.absent(),
    bool? sightersDone,
    Value<String?> rifleId = const Value.absent(),
    Value<String?> ammunitionId = const Value.absent(),
    Value<double?> currentWindMoa = const Value.absent(),
    Value<double?> currentElevMoa = const Value.absent(),
    String? aperture,
    String? location,
    String? targetNumber,
    String? title,
    String? notes,
    String? conditionsJson,
    Value<String?> eventId = const Value.absent(),
    Value<String?> eventStageId = const Value.absent(),
  }) => SeriesRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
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
    conversion: conversion.present ? conversion.value : this.conversion,
    sightersDone: sightersDone ?? this.sightersDone,
    rifleId: rifleId.present ? rifleId.value : this.rifleId,
    ammunitionId: ammunitionId.present ? ammunitionId.value : this.ammunitionId,
    currentWindMoa: currentWindMoa.present
        ? currentWindMoa.value
        : this.currentWindMoa,
    currentElevMoa: currentElevMoa.present
        ? currentElevMoa.value
        : this.currentElevMoa,
    aperture: aperture ?? this.aperture,
    location: location ?? this.location,
    targetNumber: targetNumber ?? this.targetNumber,
    title: title ?? this.title,
    notes: notes ?? this.notes,
    conditionsJson: conditionsJson ?? this.conditionsJson,
    eventId: eventId.present ? eventId.value : this.eventId,
    eventStageId: eventStageId.present ? eventStageId.value : this.eventStageId,
  );
  SeriesRow copyWithCompanion(SeriesTableCompanion data) {
    return SeriesRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      status: data.status.present ? data.status.value : this.status,
      entryMode: data.entryMode.present ? data.entryMode.value : this.entryMode,
      shotAt: data.shotAt.present ? data.shotAt.value : this.shotAt,
      faceId: data.faceId.present ? data.faceId.value : this.faceId,
      faceLabel: data.faceLabel.present ? data.faceLabel.value : this.faceLabel,
      distanceValue: data.distanceValue.present
          ? data.distanceValue.value
          : this.distanceValue,
      distanceUnit: data.distanceUnit.present
          ? data.distanceUnit.value
          : this.distanceUnit,
      targetSystem: data.targetSystem.present
          ? data.targetSystem.value
          : this.targetSystem,
      gaugeMm: data.gaugeMm.present ? data.gaugeMm.value : this.gaugeMm,
      clicksPerMoa: data.clicksPerMoa.present
          ? data.clicksPerMoa.value
          : this.clicksPerMoa,
      convertibleSighters: data.convertibleSighters.present
          ? data.convertibleSighters.value
          : this.convertibleSighters,
      countingShots: data.countingShots.present
          ? data.countingShots.value
          : this.countingShots,
      conversion: data.conversion.present
          ? data.conversion.value
          : this.conversion,
      sightersDone: data.sightersDone.present
          ? data.sightersDone.value
          : this.sightersDone,
      rifleId: data.rifleId.present ? data.rifleId.value : this.rifleId,
      ammunitionId: data.ammunitionId.present
          ? data.ammunitionId.value
          : this.ammunitionId,
      currentWindMoa: data.currentWindMoa.present
          ? data.currentWindMoa.value
          : this.currentWindMoa,
      currentElevMoa: data.currentElevMoa.present
          ? data.currentElevMoa.value
          : this.currentElevMoa,
      aperture: data.aperture.present ? data.aperture.value : this.aperture,
      location: data.location.present ? data.location.value : this.location,
      targetNumber: data.targetNumber.present
          ? data.targetNumber.value
          : this.targetNumber,
      title: data.title.present ? data.title.value : this.title,
      notes: data.notes.present ? data.notes.value : this.notes,
      conditionsJson: data.conditionsJson.present
          ? data.conditionsJson.value
          : this.conditionsJson,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      eventStageId: data.eventStageId.present
          ? data.eventStageId.value
          : this.eventStageId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeriesRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('status: $status, ')
          ..write('entryMode: $entryMode, ')
          ..write('shotAt: $shotAt, ')
          ..write('faceId: $faceId, ')
          ..write('faceLabel: $faceLabel, ')
          ..write('distanceValue: $distanceValue, ')
          ..write('distanceUnit: $distanceUnit, ')
          ..write('targetSystem: $targetSystem, ')
          ..write('gaugeMm: $gaugeMm, ')
          ..write('clicksPerMoa: $clicksPerMoa, ')
          ..write('convertibleSighters: $convertibleSighters, ')
          ..write('countingShots: $countingShots, ')
          ..write('conversion: $conversion, ')
          ..write('sightersDone: $sightersDone, ')
          ..write('rifleId: $rifleId, ')
          ..write('ammunitionId: $ammunitionId, ')
          ..write('currentWindMoa: $currentWindMoa, ')
          ..write('currentElevMoa: $currentElevMoa, ')
          ..write('aperture: $aperture, ')
          ..write('location: $location, ')
          ..write('targetNumber: $targetNumber, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('conditionsJson: $conditionsJson, ')
          ..write('eventId: $eventId, ')
          ..write('eventStageId: $eventStageId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeriesRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.status == this.status &&
          other.entryMode == this.entryMode &&
          other.shotAt == this.shotAt &&
          other.faceId == this.faceId &&
          other.faceLabel == this.faceLabel &&
          other.distanceValue == this.distanceValue &&
          other.distanceUnit == this.distanceUnit &&
          other.targetSystem == this.targetSystem &&
          other.gaugeMm == this.gaugeMm &&
          other.clicksPerMoa == this.clicksPerMoa &&
          other.convertibleSighters == this.convertibleSighters &&
          other.countingShots == this.countingShots &&
          other.conversion == this.conversion &&
          other.sightersDone == this.sightersDone &&
          other.rifleId == this.rifleId &&
          other.ammunitionId == this.ammunitionId &&
          other.currentWindMoa == this.currentWindMoa &&
          other.currentElevMoa == this.currentElevMoa &&
          other.aperture == this.aperture &&
          other.location == this.location &&
          other.targetNumber == this.targetNumber &&
          other.title == this.title &&
          other.notes == this.notes &&
          other.conditionsJson == this.conditionsJson &&
          other.eventId == this.eventId &&
          other.eventStageId == this.eventStageId);
}

class SeriesTableCompanion extends UpdateCompanion<SeriesRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<SeriesStatus> status;
  final Value<EntryMode> entryMode;
  final Value<int> shotAt;
  final Value<String> faceId;
  final Value<String> faceLabel;
  final Value<int> distanceValue;
  final Value<DistanceUnit> distanceUnit;
  final Value<TargetSystem> targetSystem;
  final Value<double> gaugeMm;
  final Value<int> clicksPerMoa;
  final Value<int> convertibleSighters;
  final Value<int> countingShots;
  final Value<Conversion?> conversion;
  final Value<bool> sightersDone;
  final Value<String?> rifleId;
  final Value<String?> ammunitionId;
  final Value<double?> currentWindMoa;
  final Value<double?> currentElevMoa;
  final Value<String> aperture;
  final Value<String> location;
  final Value<String> targetNumber;
  final Value<String> title;
  final Value<String> notes;
  final Value<String> conditionsJson;
  final Value<String?> eventId;
  final Value<String?> eventStageId;
  final Value<int> rowid;
  const SeriesTableCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.entryMode = const Value.absent(),
    this.shotAt = const Value.absent(),
    this.faceId = const Value.absent(),
    this.faceLabel = const Value.absent(),
    this.distanceValue = const Value.absent(),
    this.distanceUnit = const Value.absent(),
    this.targetSystem = const Value.absent(),
    this.gaugeMm = const Value.absent(),
    this.clicksPerMoa = const Value.absent(),
    this.convertibleSighters = const Value.absent(),
    this.countingShots = const Value.absent(),
    this.conversion = const Value.absent(),
    this.sightersDone = const Value.absent(),
    this.rifleId = const Value.absent(),
    this.ammunitionId = const Value.absent(),
    this.currentWindMoa = const Value.absent(),
    this.currentElevMoa = const Value.absent(),
    this.aperture = const Value.absent(),
    this.location = const Value.absent(),
    this.targetNumber = const Value.absent(),
    this.title = const Value.absent(),
    this.notes = const Value.absent(),
    this.conditionsJson = const Value.absent(),
    this.eventId = const Value.absent(),
    this.eventStageId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeriesTableCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required SeriesStatus status,
    required EntryMode entryMode,
    required int shotAt,
    required String faceId,
    required String faceLabel,
    required int distanceValue,
    required DistanceUnit distanceUnit,
    required TargetSystem targetSystem,
    required double gaugeMm,
    required int clicksPerMoa,
    required int convertibleSighters,
    required int countingShots,
    this.conversion = const Value.absent(),
    required bool sightersDone,
    this.rifleId = const Value.absent(),
    this.ammunitionId = const Value.absent(),
    this.currentWindMoa = const Value.absent(),
    this.currentElevMoa = const Value.absent(),
    required String aperture,
    required String location,
    required String targetNumber,
    required String title,
    required String notes,
    required String conditionsJson,
    this.eventId = const Value.absent(),
    this.eventStageId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       status = Value(status),
       entryMode = Value(entryMode),
       shotAt = Value(shotAt),
       faceId = Value(faceId),
       faceLabel = Value(faceLabel),
       distanceValue = Value(distanceValue),
       distanceUnit = Value(distanceUnit),
       targetSystem = Value(targetSystem),
       gaugeMm = Value(gaugeMm),
       clicksPerMoa = Value(clicksPerMoa),
       convertibleSighters = Value(convertibleSighters),
       countingShots = Value(countingShots),
       sightersDone = Value(sightersDone),
       aperture = Value(aperture),
       location = Value(location),
       targetNumber = Value(targetNumber),
       title = Value(title),
       notes = Value(notes),
       conditionsJson = Value(conditionsJson);
  static Insertable<SeriesRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? status,
    Expression<String>? entryMode,
    Expression<int>? shotAt,
    Expression<String>? faceId,
    Expression<String>? faceLabel,
    Expression<int>? distanceValue,
    Expression<String>? distanceUnit,
    Expression<String>? targetSystem,
    Expression<double>? gaugeMm,
    Expression<int>? clicksPerMoa,
    Expression<int>? convertibleSighters,
    Expression<int>? countingShots,
    Expression<String>? conversion,
    Expression<bool>? sightersDone,
    Expression<String>? rifleId,
    Expression<String>? ammunitionId,
    Expression<double>? currentWindMoa,
    Expression<double>? currentElevMoa,
    Expression<String>? aperture,
    Expression<String>? location,
    Expression<String>? targetNumber,
    Expression<String>? title,
    Expression<String>? notes,
    Expression<String>? conditionsJson,
    Expression<String>? eventId,
    Expression<String>? eventStageId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (deletedAt != null) 'deletedAt': deletedAt,
      if (status != null) 'status': status,
      if (entryMode != null) 'entryMode': entryMode,
      if (shotAt != null) 'shotAt': shotAt,
      if (faceId != null) 'faceId': faceId,
      if (faceLabel != null) 'faceLabel': faceLabel,
      if (distanceValue != null) 'distanceValue': distanceValue,
      if (distanceUnit != null) 'distanceUnit': distanceUnit,
      if (targetSystem != null) 'targetSystem': targetSystem,
      if (gaugeMm != null) 'gaugeMm': gaugeMm,
      if (clicksPerMoa != null) 'clicksPerMoa': clicksPerMoa,
      if (convertibleSighters != null)
        'convertibleSighters': convertibleSighters,
      if (countingShots != null) 'countingShots': countingShots,
      if (conversion != null) 'conversion': conversion,
      if (sightersDone != null) 'sightersDone': sightersDone,
      if (rifleId != null) 'rifleId': rifleId,
      if (ammunitionId != null) 'ammunitionId': ammunitionId,
      if (currentWindMoa != null) 'currentWindMoa': currentWindMoa,
      if (currentElevMoa != null) 'currentElevMoa': currentElevMoa,
      if (aperture != null) 'aperture': aperture,
      if (location != null) 'location': location,
      if (targetNumber != null) 'targetNumber': targetNumber,
      if (title != null) 'title': title,
      if (notes != null) 'notes': notes,
      if (conditionsJson != null) 'conditionsJson': conditionsJson,
      if (eventId != null) 'eventId': eventId,
      if (eventStageId != null) 'eventStageId': eventStageId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeriesTableCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<SeriesStatus>? status,
    Value<EntryMode>? entryMode,
    Value<int>? shotAt,
    Value<String>? faceId,
    Value<String>? faceLabel,
    Value<int>? distanceValue,
    Value<DistanceUnit>? distanceUnit,
    Value<TargetSystem>? targetSystem,
    Value<double>? gaugeMm,
    Value<int>? clicksPerMoa,
    Value<int>? convertibleSighters,
    Value<int>? countingShots,
    Value<Conversion?>? conversion,
    Value<bool>? sightersDone,
    Value<String?>? rifleId,
    Value<String?>? ammunitionId,
    Value<double?>? currentWindMoa,
    Value<double?>? currentElevMoa,
    Value<String>? aperture,
    Value<String>? location,
    Value<String>? targetNumber,
    Value<String>? title,
    Value<String>? notes,
    Value<String>? conditionsJson,
    Value<String?>? eventId,
    Value<String?>? eventStageId,
    Value<int>? rowid,
  }) {
    return SeriesTableCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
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
      conversion: conversion ?? this.conversion,
      sightersDone: sightersDone ?? this.sightersDone,
      rifleId: rifleId ?? this.rifleId,
      ammunitionId: ammunitionId ?? this.ammunitionId,
      currentWindMoa: currentWindMoa ?? this.currentWindMoa,
      currentElevMoa: currentElevMoa ?? this.currentElevMoa,
      aperture: aperture ?? this.aperture,
      location: location ?? this.location,
      targetNumber: targetNumber ?? this.targetNumber,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      conditionsJson: conditionsJson ?? this.conditionsJson,
      eventId: eventId ?? this.eventId,
      eventStageId: eventStageId ?? this.eventStageId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deletedAt'] = Variable<int>(deletedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $SeriesTableTable.$converterstatus.toSql(status.value),
      );
    }
    if (entryMode.present) {
      map['entryMode'] = Variable<String>(
        $SeriesTableTable.$converterentryMode.toSql(entryMode.value),
      );
    }
    if (shotAt.present) {
      map['shotAt'] = Variable<int>(shotAt.value);
    }
    if (faceId.present) {
      map['faceId'] = Variable<String>(faceId.value);
    }
    if (faceLabel.present) {
      map['faceLabel'] = Variable<String>(faceLabel.value);
    }
    if (distanceValue.present) {
      map['distanceValue'] = Variable<int>(distanceValue.value);
    }
    if (distanceUnit.present) {
      map['distanceUnit'] = Variable<String>(
        $SeriesTableTable.$converterdistanceUnit.toSql(distanceUnit.value),
      );
    }
    if (targetSystem.present) {
      map['targetSystem'] = Variable<String>(
        $SeriesTableTable.$convertertargetSystem.toSql(targetSystem.value),
      );
    }
    if (gaugeMm.present) {
      map['gaugeMm'] = Variable<double>(gaugeMm.value);
    }
    if (clicksPerMoa.present) {
      map['clicksPerMoa'] = Variable<int>(clicksPerMoa.value);
    }
    if (convertibleSighters.present) {
      map['convertibleSighters'] = Variable<int>(convertibleSighters.value);
    }
    if (countingShots.present) {
      map['countingShots'] = Variable<int>(countingShots.value);
    }
    if (conversion.present) {
      map['conversion'] = Variable<String>(
        $SeriesTableTable.$converterconversionn.toSql(conversion.value),
      );
    }
    if (sightersDone.present) {
      map['sightersDone'] = Variable<bool>(sightersDone.value);
    }
    if (rifleId.present) {
      map['rifleId'] = Variable<String>(rifleId.value);
    }
    if (ammunitionId.present) {
      map['ammunitionId'] = Variable<String>(ammunitionId.value);
    }
    if (currentWindMoa.present) {
      map['currentWindMoa'] = Variable<double>(currentWindMoa.value);
    }
    if (currentElevMoa.present) {
      map['currentElevMoa'] = Variable<double>(currentElevMoa.value);
    }
    if (aperture.present) {
      map['aperture'] = Variable<String>(aperture.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (targetNumber.present) {
      map['targetNumber'] = Variable<String>(targetNumber.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (conditionsJson.present) {
      map['conditionsJson'] = Variable<String>(conditionsJson.value);
    }
    if (eventId.present) {
      map['eventId'] = Variable<String>(eventId.value);
    }
    if (eventStageId.present) {
      map['eventStageId'] = Variable<String>(eventStageId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeriesTableCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('status: $status, ')
          ..write('entryMode: $entryMode, ')
          ..write('shotAt: $shotAt, ')
          ..write('faceId: $faceId, ')
          ..write('faceLabel: $faceLabel, ')
          ..write('distanceValue: $distanceValue, ')
          ..write('distanceUnit: $distanceUnit, ')
          ..write('targetSystem: $targetSystem, ')
          ..write('gaugeMm: $gaugeMm, ')
          ..write('clicksPerMoa: $clicksPerMoa, ')
          ..write('convertibleSighters: $convertibleSighters, ')
          ..write('countingShots: $countingShots, ')
          ..write('conversion: $conversion, ')
          ..write('sightersDone: $sightersDone, ')
          ..write('rifleId: $rifleId, ')
          ..write('ammunitionId: $ammunitionId, ')
          ..write('currentWindMoa: $currentWindMoa, ')
          ..write('currentElevMoa: $currentElevMoa, ')
          ..write('aperture: $aperture, ')
          ..write('location: $location, ')
          ..write('targetNumber: $targetNumber, ')
          ..write('title: $title, ')
          ..write('notes: $notes, ')
          ..write('conditionsJson: $conditionsJson, ')
          ..write('eventId: $eventId, ')
          ..write('eventStageId: $eventStageId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SightRecordsTable extends SightRecords
    with TableInfo<$SightRecordsTable, SightRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SightRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deletedAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rifleIdMeta = const VerificationMeta(
    'rifleId',
  );
  @override
  late final GeneratedColumn<String> rifleId = GeneratedColumn<String>(
    'rifleId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES rifles (id)',
    ),
  );
  static const VerificationMeta _ammunitionIdMeta = const VerificationMeta(
    'ammunitionId',
  );
  @override
  late final GeneratedColumn<String> ammunitionId = GeneratedColumn<String>(
    'ammunitionId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ammunition (id)',
    ),
  );
  static const VerificationMeta _distanceValueMeta = const VerificationMeta(
    'distanceValue',
  );
  @override
  late final GeneratedColumn<int> distanceValue = GeneratedColumn<int>(
    'distanceValue',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DistanceUnit, String>
  distanceUnit = GeneratedColumn<String>(
    'distanceUnit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<DistanceUnit>($SightRecordsTable.$converterdistanceUnit);
  static const VerificationMeta _elevationMoaMeta = const VerificationMeta(
    'elevationMoa',
  );
  @override
  late final GeneratedColumn<double> elevationMoa = GeneratedColumn<double>(
    'elevationMoa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windZeroMoaMeta = const VerificationMeta(
    'windZeroMoa',
  );
  @override
  late final GeneratedColumn<double> windZeroMoa = GeneratedColumn<double>(
    'windZeroMoa',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _apertureMeta = const VerificationMeta(
    'aperture',
  );
  @override
  late final GeneratedColumn<String> aperture = GeneratedColumn<String>(
    'aperture',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceSeriesIdMeta = const VerificationMeta(
    'sourceSeriesId',
  );
  @override
  late final GeneratedColumn<String> sourceSeriesId = GeneratedColumn<String>(
    'sourceSeriesId',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES series (id)',
    ),
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
    'recordedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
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
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sight_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SightRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deletedAt')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deletedAt']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('rifleId')) {
      context.handle(
        _rifleIdMeta,
        rifleId.isAcceptableOrUnknown(data['rifleId']!, _rifleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_rifleIdMeta);
    }
    if (data.containsKey('ammunitionId')) {
      context.handle(
        _ammunitionIdMeta,
        ammunitionId.isAcceptableOrUnknown(
          data['ammunitionId']!,
          _ammunitionIdMeta,
        ),
      );
    }
    if (data.containsKey('distanceValue')) {
      context.handle(
        _distanceValueMeta,
        distanceValue.isAcceptableOrUnknown(
          data['distanceValue']!,
          _distanceValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_distanceValueMeta);
    }
    if (data.containsKey('elevationMoa')) {
      context.handle(
        _elevationMoaMeta,
        elevationMoa.isAcceptableOrUnknown(
          data['elevationMoa']!,
          _elevationMoaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_elevationMoaMeta);
    }
    if (data.containsKey('windZeroMoa')) {
      context.handle(
        _windZeroMoaMeta,
        windZeroMoa.isAcceptableOrUnknown(
          data['windZeroMoa']!,
          _windZeroMoaMeta,
        ),
      );
    }
    if (data.containsKey('aperture')) {
      context.handle(
        _apertureMeta,
        aperture.isAcceptableOrUnknown(data['aperture']!, _apertureMeta),
      );
    } else if (isInserting) {
      context.missing(_apertureMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('sourceSeriesId')) {
      context.handle(
        _sourceSeriesIdMeta,
        sourceSeriesId.isAcceptableOrUnknown(
          data['sourceSeriesId']!,
          _sourceSeriesIdMeta,
        ),
      );
    }
    if (data.containsKey('recordedAt')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recordedAt']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SightRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SightRecordRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deletedAt'],
      ),
      rifleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rifleId'],
      )!,
      ammunitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ammunitionId'],
      ),
      distanceValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}distanceValue'],
      )!,
      distanceUnit: $SightRecordsTable.$converterdistanceUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}distanceUnit'],
        )!,
      ),
      elevationMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevationMoa'],
      )!,
      windZeroMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}windZeroMoa'],
      )!,
      aperture: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aperture'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      sourceSeriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sourceSeriesId'],
      ),
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recordedAt'],
      )!,
    );
  }

  @override
  $SightRecordsTable createAlias(String alias) {
    return $SightRecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DistanceUnit, String, String>
  $converterdistanceUnit = const EnumNameConverter<DistanceUnit>(
    DistanceUnit.values,
  );
}

class SightRecordRow extends DataClass implements Insertable<SightRecordRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  final String rifleId;
  final String? ammunitionId;
  final int distanceValue;
  final DistanceUnit distanceUnit;
  final double elevationMoa;
  final double windZeroMoa;
  final String aperture;
  final String note;
  final String? sourceSeriesId;
  final int recordedAt;
  const SightRecordRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.rifleId,
    this.ammunitionId,
    required this.distanceValue,
    required this.distanceUnit,
    required this.elevationMoa,
    required this.windZeroMoa,
    required this.aperture,
    required this.note,
    this.sourceSeriesId,
    required this.recordedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['createdAt'] = Variable<int>(createdAt);
    map['updatedAt'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deletedAt'] = Variable<int>(deletedAt);
    }
    map['rifleId'] = Variable<String>(rifleId);
    if (!nullToAbsent || ammunitionId != null) {
      map['ammunitionId'] = Variable<String>(ammunitionId);
    }
    map['distanceValue'] = Variable<int>(distanceValue);
    {
      map['distanceUnit'] = Variable<String>(
        $SightRecordsTable.$converterdistanceUnit.toSql(distanceUnit),
      );
    }
    map['elevationMoa'] = Variable<double>(elevationMoa);
    map['windZeroMoa'] = Variable<double>(windZeroMoa);
    map['aperture'] = Variable<String>(aperture);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || sourceSeriesId != null) {
      map['sourceSeriesId'] = Variable<String>(sourceSeriesId);
    }
    map['recordedAt'] = Variable<int>(recordedAt);
    return map;
  }

  SightRecordsCompanion toCompanion(bool nullToAbsent) {
    return SightRecordsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      rifleId: Value(rifleId),
      ammunitionId: ammunitionId == null && nullToAbsent
          ? const Value.absent()
          : Value(ammunitionId),
      distanceValue: Value(distanceValue),
      distanceUnit: Value(distanceUnit),
      elevationMoa: Value(elevationMoa),
      windZeroMoa: Value(windZeroMoa),
      aperture: Value(aperture),
      note: Value(note),
      sourceSeriesId: sourceSeriesId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceSeriesId),
      recordedAt: Value(recordedAt),
    );
  }

  factory SightRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SightRecordRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      rifleId: serializer.fromJson<String>(json['rifleId']),
      ammunitionId: serializer.fromJson<String?>(json['ammunitionId']),
      distanceValue: serializer.fromJson<int>(json['distanceValue']),
      distanceUnit: $SightRecordsTable.$converterdistanceUnit.fromJson(
        serializer.fromJson<String>(json['distanceUnit']),
      ),
      elevationMoa: serializer.fromJson<double>(json['elevationMoa']),
      windZeroMoa: serializer.fromJson<double>(json['windZeroMoa']),
      aperture: serializer.fromJson<String>(json['aperture']),
      note: serializer.fromJson<String>(json['note']),
      sourceSeriesId: serializer.fromJson<String?>(json['sourceSeriesId']),
      recordedAt: serializer.fromJson<int>(json['recordedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'rifleId': serializer.toJson<String>(rifleId),
      'ammunitionId': serializer.toJson<String?>(ammunitionId),
      'distanceValue': serializer.toJson<int>(distanceValue),
      'distanceUnit': serializer.toJson<String>(
        $SightRecordsTable.$converterdistanceUnit.toJson(distanceUnit),
      ),
      'elevationMoa': serializer.toJson<double>(elevationMoa),
      'windZeroMoa': serializer.toJson<double>(windZeroMoa),
      'aperture': serializer.toJson<String>(aperture),
      'note': serializer.toJson<String>(note),
      'sourceSeriesId': serializer.toJson<String?>(sourceSeriesId),
      'recordedAt': serializer.toJson<int>(recordedAt),
    };
  }

  SightRecordRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? rifleId,
    Value<String?> ammunitionId = const Value.absent(),
    int? distanceValue,
    DistanceUnit? distanceUnit,
    double? elevationMoa,
    double? windZeroMoa,
    String? aperture,
    String? note,
    Value<String?> sourceSeriesId = const Value.absent(),
    int? recordedAt,
  }) => SightRecordRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    rifleId: rifleId ?? this.rifleId,
    ammunitionId: ammunitionId.present ? ammunitionId.value : this.ammunitionId,
    distanceValue: distanceValue ?? this.distanceValue,
    distanceUnit: distanceUnit ?? this.distanceUnit,
    elevationMoa: elevationMoa ?? this.elevationMoa,
    windZeroMoa: windZeroMoa ?? this.windZeroMoa,
    aperture: aperture ?? this.aperture,
    note: note ?? this.note,
    sourceSeriesId: sourceSeriesId.present
        ? sourceSeriesId.value
        : this.sourceSeriesId,
    recordedAt: recordedAt ?? this.recordedAt,
  );
  SightRecordRow copyWithCompanion(SightRecordsCompanion data) {
    return SightRecordRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      rifleId: data.rifleId.present ? data.rifleId.value : this.rifleId,
      ammunitionId: data.ammunitionId.present
          ? data.ammunitionId.value
          : this.ammunitionId,
      distanceValue: data.distanceValue.present
          ? data.distanceValue.value
          : this.distanceValue,
      distanceUnit: data.distanceUnit.present
          ? data.distanceUnit.value
          : this.distanceUnit,
      elevationMoa: data.elevationMoa.present
          ? data.elevationMoa.value
          : this.elevationMoa,
      windZeroMoa: data.windZeroMoa.present
          ? data.windZeroMoa.value
          : this.windZeroMoa,
      aperture: data.aperture.present ? data.aperture.value : this.aperture,
      note: data.note.present ? data.note.value : this.note,
      sourceSeriesId: data.sourceSeriesId.present
          ? data.sourceSeriesId.value
          : this.sourceSeriesId,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SightRecordRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rifleId: $rifleId, ')
          ..write('ammunitionId: $ammunitionId, ')
          ..write('distanceValue: $distanceValue, ')
          ..write('distanceUnit: $distanceUnit, ')
          ..write('elevationMoa: $elevationMoa, ')
          ..write('windZeroMoa: $windZeroMoa, ')
          ..write('aperture: $aperture, ')
          ..write('note: $note, ')
          ..write('sourceSeriesId: $sourceSeriesId, ')
          ..write('recordedAt: $recordedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SightRecordRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.rifleId == this.rifleId &&
          other.ammunitionId == this.ammunitionId &&
          other.distanceValue == this.distanceValue &&
          other.distanceUnit == this.distanceUnit &&
          other.elevationMoa == this.elevationMoa &&
          other.windZeroMoa == this.windZeroMoa &&
          other.aperture == this.aperture &&
          other.note == this.note &&
          other.sourceSeriesId == this.sourceSeriesId &&
          other.recordedAt == this.recordedAt);
}

class SightRecordsCompanion extends UpdateCompanion<SightRecordRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> rifleId;
  final Value<String?> ammunitionId;
  final Value<int> distanceValue;
  final Value<DistanceUnit> distanceUnit;
  final Value<double> elevationMoa;
  final Value<double> windZeroMoa;
  final Value<String> aperture;
  final Value<String> note;
  final Value<String?> sourceSeriesId;
  final Value<int> recordedAt;
  final Value<int> rowid;
  const SightRecordsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rifleId = const Value.absent(),
    this.ammunitionId = const Value.absent(),
    this.distanceValue = const Value.absent(),
    this.distanceUnit = const Value.absent(),
    this.elevationMoa = const Value.absent(),
    this.windZeroMoa = const Value.absent(),
    this.aperture = const Value.absent(),
    this.note = const Value.absent(),
    this.sourceSeriesId = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SightRecordsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String rifleId,
    this.ammunitionId = const Value.absent(),
    required int distanceValue,
    required DistanceUnit distanceUnit,
    required double elevationMoa,
    this.windZeroMoa = const Value.absent(),
    required String aperture,
    required String note,
    this.sourceSeriesId = const Value.absent(),
    required int recordedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       rifleId = Value(rifleId),
       distanceValue = Value(distanceValue),
       distanceUnit = Value(distanceUnit),
       elevationMoa = Value(elevationMoa),
       aperture = Value(aperture),
       note = Value(note),
       recordedAt = Value(recordedAt);
  static Insertable<SightRecordRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? rifleId,
    Expression<String>? ammunitionId,
    Expression<int>? distanceValue,
    Expression<String>? distanceUnit,
    Expression<double>? elevationMoa,
    Expression<double>? windZeroMoa,
    Expression<String>? aperture,
    Expression<String>? note,
    Expression<String>? sourceSeriesId,
    Expression<int>? recordedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (deletedAt != null) 'deletedAt': deletedAt,
      if (rifleId != null) 'rifleId': rifleId,
      if (ammunitionId != null) 'ammunitionId': ammunitionId,
      if (distanceValue != null) 'distanceValue': distanceValue,
      if (distanceUnit != null) 'distanceUnit': distanceUnit,
      if (elevationMoa != null) 'elevationMoa': elevationMoa,
      if (windZeroMoa != null) 'windZeroMoa': windZeroMoa,
      if (aperture != null) 'aperture': aperture,
      if (note != null) 'note': note,
      if (sourceSeriesId != null) 'sourceSeriesId': sourceSeriesId,
      if (recordedAt != null) 'recordedAt': recordedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SightRecordsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? rifleId,
    Value<String?>? ammunitionId,
    Value<int>? distanceValue,
    Value<DistanceUnit>? distanceUnit,
    Value<double>? elevationMoa,
    Value<double>? windZeroMoa,
    Value<String>? aperture,
    Value<String>? note,
    Value<String?>? sourceSeriesId,
    Value<int>? recordedAt,
    Value<int>? rowid,
  }) {
    return SightRecordsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rifleId: rifleId ?? this.rifleId,
      ammunitionId: ammunitionId ?? this.ammunitionId,
      distanceValue: distanceValue ?? this.distanceValue,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      elevationMoa: elevationMoa ?? this.elevationMoa,
      windZeroMoa: windZeroMoa ?? this.windZeroMoa,
      aperture: aperture ?? this.aperture,
      note: note ?? this.note,
      sourceSeriesId: sourceSeriesId ?? this.sourceSeriesId,
      recordedAt: recordedAt ?? this.recordedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deletedAt'] = Variable<int>(deletedAt.value);
    }
    if (rifleId.present) {
      map['rifleId'] = Variable<String>(rifleId.value);
    }
    if (ammunitionId.present) {
      map['ammunitionId'] = Variable<String>(ammunitionId.value);
    }
    if (distanceValue.present) {
      map['distanceValue'] = Variable<int>(distanceValue.value);
    }
    if (distanceUnit.present) {
      map['distanceUnit'] = Variable<String>(
        $SightRecordsTable.$converterdistanceUnit.toSql(distanceUnit.value),
      );
    }
    if (elevationMoa.present) {
      map['elevationMoa'] = Variable<double>(elevationMoa.value);
    }
    if (windZeroMoa.present) {
      map['windZeroMoa'] = Variable<double>(windZeroMoa.value);
    }
    if (aperture.present) {
      map['aperture'] = Variable<String>(aperture.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (sourceSeriesId.present) {
      map['sourceSeriesId'] = Variable<String>(sourceSeriesId.value);
    }
    if (recordedAt.present) {
      map['recordedAt'] = Variable<int>(recordedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SightRecordsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rifleId: $rifleId, ')
          ..write('ammunitionId: $ammunitionId, ')
          ..write('distanceValue: $distanceValue, ')
          ..write('distanceUnit: $distanceUnit, ')
          ..write('elevationMoa: $elevationMoa, ')
          ..write('windZeroMoa: $windZeroMoa, ')
          ..write('aperture: $aperture, ')
          ..write('note: $note, ')
          ..write('sourceSeriesId: $sourceSeriesId, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShotsTable extends Shots with TableInfo<$ShotsTable, ShotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'createdAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deletedAt',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriesIdMeta = const VerificationMeta(
    'seriesId',
  );
  @override
  late final GeneratedColumn<String> seriesId = GeneratedColumn<String>(
    'seriesId',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES series (id)',
    ),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ShotKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ShotKind>($ShotsTable.$converterkind);
  static const VerificationMeta _xMmMeta = const VerificationMeta('xMm');
  @override
  late final GeneratedColumn<double> xMm = GeneratedColumn<double>(
    'xMm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yMmMeta = const VerificationMeta('yMm');
  @override
  late final GeneratedColumn<double> yMm = GeneratedColumn<double>(
    'yMm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _computedZoneMeta = const VerificationMeta(
    'computedZone',
  );
  @override
  late final GeneratedColumn<String> computedZone = GeneratedColumn<String>(
    'computedZone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signalledZoneMeta = const VerificationMeta(
    'signalledZone',
  );
  @override
  late final GeneratedColumn<String> signalledZone = GeneratedColumn<String>(
    'signalledZone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _windMoaMeta = const VerificationMeta(
    'windMoa',
  );
  @override
  late final GeneratedColumn<double> windMoa = GeneratedColumn<double>(
    'windMoa',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _elevMoaMeta = const VerificationMeta(
    'elevMoa',
  );
  @override
  late final GeneratedColumn<double> elevMoa = GeneratedColumn<double>(
    'elevMoa',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ShotCall?, String> call =
      GeneratedColumn<String>(
        'call',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ShotCall?>($ShotsTable.$convertercalln);
  static const VerificationMeta _excludedFromGroupMeta = const VerificationMeta(
    'excludedFromGroup',
  );
  @override
  late final GeneratedColumn<bool> excludedFromGroup = GeneratedColumn<bool>(
    'excludedFromGroup',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excludedFromGroup" IN (0, 1))',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedJsonMeta = const VerificationMeta(
    'importedJson',
  );
  @override
  late final GeneratedColumn<String> importedJson = GeneratedColumn<String>(
    'importedJson',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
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
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shots';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShotRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('createdAt')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['createdAt']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deletedAt')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deletedAt']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('seriesId')) {
      context.handle(
        _seriesIdMeta,
        seriesId.isAcceptableOrUnknown(data['seriesId']!, _seriesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_seriesIdMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    } else if (isInserting) {
      context.missing(_seqMeta);
    }
    if (data.containsKey('xMm')) {
      context.handle(
        _xMmMeta,
        xMm.isAcceptableOrUnknown(data['xMm']!, _xMmMeta),
      );
    }
    if (data.containsKey('yMm')) {
      context.handle(
        _yMmMeta,
        yMm.isAcceptableOrUnknown(data['yMm']!, _yMmMeta),
      );
    }
    if (data.containsKey('computedZone')) {
      context.handle(
        _computedZoneMeta,
        computedZone.isAcceptableOrUnknown(
          data['computedZone']!,
          _computedZoneMeta,
        ),
      );
    }
    if (data.containsKey('signalledZone')) {
      context.handle(
        _signalledZoneMeta,
        signalledZone.isAcceptableOrUnknown(
          data['signalledZone']!,
          _signalledZoneMeta,
        ),
      );
    }
    if (data.containsKey('windMoa')) {
      context.handle(
        _windMoaMeta,
        windMoa.isAcceptableOrUnknown(data['windMoa']!, _windMoaMeta),
      );
    }
    if (data.containsKey('elevMoa')) {
      context.handle(
        _elevMoaMeta,
        elevMoa.isAcceptableOrUnknown(data['elevMoa']!, _elevMoaMeta),
      );
    }
    if (data.containsKey('excludedFromGroup')) {
      context.handle(
        _excludedFromGroupMeta,
        excludedFromGroup.isAcceptableOrUnknown(
          data['excludedFromGroup']!,
          _excludedFromGroupMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_excludedFromGroupMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('importedJson')) {
      context.handle(
        _importedJsonMeta,
        importedJson.isAcceptableOrUnknown(
          data['importedJson']!,
          _importedJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShotRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}createdAt'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deletedAt'],
      ),
      seriesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seriesId'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      kind: $ShotsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      xMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}xMm'],
      ),
      yMm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}yMm'],
      ),
      computedZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}computedZone'],
      ),
      signalledZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signalledZone'],
      ),
      windMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}windMoa'],
      ),
      elevMoa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevMoa'],
      ),
      call: $ShotsTable.$convertercalln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}call'],
        ),
      ),
      excludedFromGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excludedFromGroup'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      importedJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}importedJson'],
      ),
    );
  }

  @override
  $ShotsTable createAlias(String alias) {
    return $ShotsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ShotKind, String, String> $converterkind =
      const EnumNameConverter<ShotKind>(ShotKind.values);
  static JsonTypeConverter2<ShotCall, String, String> $convertercall =
      const EnumNameConverter<ShotCall>(ShotCall.values);
  static JsonTypeConverter2<ShotCall?, String?, String?> $convertercalln =
      JsonTypeConverter2.asNullable($convertercall);
}

class ShotRow extends DataClass implements Insertable<ShotRow> {
  final String id;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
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
  const ShotRow({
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
    required this.excludedFromGroup,
    required this.note,
    this.importedJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['createdAt'] = Variable<int>(createdAt);
    map['updatedAt'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deletedAt'] = Variable<int>(deletedAt);
    }
    map['seriesId'] = Variable<String>(seriesId);
    map['seq'] = Variable<int>(seq);
    {
      map['kind'] = Variable<String>($ShotsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || xMm != null) {
      map['xMm'] = Variable<double>(xMm);
    }
    if (!nullToAbsent || yMm != null) {
      map['yMm'] = Variable<double>(yMm);
    }
    if (!nullToAbsent || computedZone != null) {
      map['computedZone'] = Variable<String>(computedZone);
    }
    if (!nullToAbsent || signalledZone != null) {
      map['signalledZone'] = Variable<String>(signalledZone);
    }
    if (!nullToAbsent || windMoa != null) {
      map['windMoa'] = Variable<double>(windMoa);
    }
    if (!nullToAbsent || elevMoa != null) {
      map['elevMoa'] = Variable<double>(elevMoa);
    }
    if (!nullToAbsent || call != null) {
      map['call'] = Variable<String>($ShotsTable.$convertercalln.toSql(call));
    }
    map['excludedFromGroup'] = Variable<bool>(excludedFromGroup);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || importedJson != null) {
      map['importedJson'] = Variable<String>(importedJson);
    }
    return map;
  }

  ShotsCompanion toCompanion(bool nullToAbsent) {
    return ShotsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      seriesId: Value(seriesId),
      seq: Value(seq),
      kind: Value(kind),
      xMm: xMm == null && nullToAbsent ? const Value.absent() : Value(xMm),
      yMm: yMm == null && nullToAbsent ? const Value.absent() : Value(yMm),
      computedZone: computedZone == null && nullToAbsent
          ? const Value.absent()
          : Value(computedZone),
      signalledZone: signalledZone == null && nullToAbsent
          ? const Value.absent()
          : Value(signalledZone),
      windMoa: windMoa == null && nullToAbsent
          ? const Value.absent()
          : Value(windMoa),
      elevMoa: elevMoa == null && nullToAbsent
          ? const Value.absent()
          : Value(elevMoa),
      call: call == null && nullToAbsent ? const Value.absent() : Value(call),
      excludedFromGroup: Value(excludedFromGroup),
      note: Value(note),
      importedJson: importedJson == null && nullToAbsent
          ? const Value.absent()
          : Value(importedJson),
    );
  }

  factory ShotRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShotRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      seriesId: serializer.fromJson<String>(json['seriesId']),
      seq: serializer.fromJson<int>(json['seq']),
      kind: $ShotsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      xMm: serializer.fromJson<double?>(json['xMm']),
      yMm: serializer.fromJson<double?>(json['yMm']),
      computedZone: serializer.fromJson<String?>(json['computedZone']),
      signalledZone: serializer.fromJson<String?>(json['signalledZone']),
      windMoa: serializer.fromJson<double?>(json['windMoa']),
      elevMoa: serializer.fromJson<double?>(json['elevMoa']),
      call: $ShotsTable.$convertercalln.fromJson(
        serializer.fromJson<String?>(json['call']),
      ),
      excludedFromGroup: serializer.fromJson<bool>(json['excludedFromGroup']),
      note: serializer.fromJson<String>(json['note']),
      importedJson: serializer.fromJson<String?>(json['importedJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'seriesId': serializer.toJson<String>(seriesId),
      'seq': serializer.toJson<int>(seq),
      'kind': serializer.toJson<String>(
        $ShotsTable.$converterkind.toJson(kind),
      ),
      'xMm': serializer.toJson<double?>(xMm),
      'yMm': serializer.toJson<double?>(yMm),
      'computedZone': serializer.toJson<String?>(computedZone),
      'signalledZone': serializer.toJson<String?>(signalledZone),
      'windMoa': serializer.toJson<double?>(windMoa),
      'elevMoa': serializer.toJson<double?>(elevMoa),
      'call': serializer.toJson<String?>(
        $ShotsTable.$convertercalln.toJson(call),
      ),
      'excludedFromGroup': serializer.toJson<bool>(excludedFromGroup),
      'note': serializer.toJson<String>(note),
      'importedJson': serializer.toJson<String?>(importedJson),
    };
  }

  ShotRow copyWith({
    String? id,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
    String? seriesId,
    int? seq,
    ShotKind? kind,
    Value<double?> xMm = const Value.absent(),
    Value<double?> yMm = const Value.absent(),
    Value<String?> computedZone = const Value.absent(),
    Value<String?> signalledZone = const Value.absent(),
    Value<double?> windMoa = const Value.absent(),
    Value<double?> elevMoa = const Value.absent(),
    Value<ShotCall?> call = const Value.absent(),
    bool? excludedFromGroup,
    String? note,
    Value<String?> importedJson = const Value.absent(),
  }) => ShotRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    seriesId: seriesId ?? this.seriesId,
    seq: seq ?? this.seq,
    kind: kind ?? this.kind,
    xMm: xMm.present ? xMm.value : this.xMm,
    yMm: yMm.present ? yMm.value : this.yMm,
    computedZone: computedZone.present ? computedZone.value : this.computedZone,
    signalledZone: signalledZone.present
        ? signalledZone.value
        : this.signalledZone,
    windMoa: windMoa.present ? windMoa.value : this.windMoa,
    elevMoa: elevMoa.present ? elevMoa.value : this.elevMoa,
    call: call.present ? call.value : this.call,
    excludedFromGroup: excludedFromGroup ?? this.excludedFromGroup,
    note: note ?? this.note,
    importedJson: importedJson.present ? importedJson.value : this.importedJson,
  );
  ShotRow copyWithCompanion(ShotsCompanion data) {
    return ShotRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      seriesId: data.seriesId.present ? data.seriesId.value : this.seriesId,
      seq: data.seq.present ? data.seq.value : this.seq,
      kind: data.kind.present ? data.kind.value : this.kind,
      xMm: data.xMm.present ? data.xMm.value : this.xMm,
      yMm: data.yMm.present ? data.yMm.value : this.yMm,
      computedZone: data.computedZone.present
          ? data.computedZone.value
          : this.computedZone,
      signalledZone: data.signalledZone.present
          ? data.signalledZone.value
          : this.signalledZone,
      windMoa: data.windMoa.present ? data.windMoa.value : this.windMoa,
      elevMoa: data.elevMoa.present ? data.elevMoa.value : this.elevMoa,
      call: data.call.present ? data.call.value : this.call,
      excludedFromGroup: data.excludedFromGroup.present
          ? data.excludedFromGroup.value
          : this.excludedFromGroup,
      note: data.note.present ? data.note.value : this.note,
      importedJson: data.importedJson.present
          ? data.importedJson.value
          : this.importedJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShotRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('seriesId: $seriesId, ')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('xMm: $xMm, ')
          ..write('yMm: $yMm, ')
          ..write('computedZone: $computedZone, ')
          ..write('signalledZone: $signalledZone, ')
          ..write('windMoa: $windMoa, ')
          ..write('elevMoa: $elevMoa, ')
          ..write('call: $call, ')
          ..write('excludedFromGroup: $excludedFromGroup, ')
          ..write('note: $note, ')
          ..write('importedJson: $importedJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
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
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShotRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.seriesId == this.seriesId &&
          other.seq == this.seq &&
          other.kind == this.kind &&
          other.xMm == this.xMm &&
          other.yMm == this.yMm &&
          other.computedZone == this.computedZone &&
          other.signalledZone == this.signalledZone &&
          other.windMoa == this.windMoa &&
          other.elevMoa == this.elevMoa &&
          other.call == this.call &&
          other.excludedFromGroup == this.excludedFromGroup &&
          other.note == this.note &&
          other.importedJson == this.importedJson);
}

class ShotsCompanion extends UpdateCompanion<ShotRow> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<String> seriesId;
  final Value<int> seq;
  final Value<ShotKind> kind;
  final Value<double?> xMm;
  final Value<double?> yMm;
  final Value<String?> computedZone;
  final Value<String?> signalledZone;
  final Value<double?> windMoa;
  final Value<double?> elevMoa;
  final Value<ShotCall?> call;
  final Value<bool> excludedFromGroup;
  final Value<String> note;
  final Value<String?> importedJson;
  final Value<int> rowid;
  const ShotsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.seriesId = const Value.absent(),
    this.seq = const Value.absent(),
    this.kind = const Value.absent(),
    this.xMm = const Value.absent(),
    this.yMm = const Value.absent(),
    this.computedZone = const Value.absent(),
    this.signalledZone = const Value.absent(),
    this.windMoa = const Value.absent(),
    this.elevMoa = const Value.absent(),
    this.call = const Value.absent(),
    this.excludedFromGroup = const Value.absent(),
    this.note = const Value.absent(),
    this.importedJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShotsCompanion.insert({
    required String id,
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    required String seriesId,
    required int seq,
    required ShotKind kind,
    this.xMm = const Value.absent(),
    this.yMm = const Value.absent(),
    this.computedZone = const Value.absent(),
    this.signalledZone = const Value.absent(),
    this.windMoa = const Value.absent(),
    this.elevMoa = const Value.absent(),
    this.call = const Value.absent(),
    required bool excludedFromGroup,
    required String note,
    this.importedJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       seriesId = Value(seriesId),
       seq = Value(seq),
       kind = Value(kind),
       excludedFromGroup = Value(excludedFromGroup),
       note = Value(note);
  static Insertable<ShotRow> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<String>? seriesId,
    Expression<int>? seq,
    Expression<String>? kind,
    Expression<double>? xMm,
    Expression<double>? yMm,
    Expression<String>? computedZone,
    Expression<String>? signalledZone,
    Expression<double>? windMoa,
    Expression<double>? elevMoa,
    Expression<String>? call,
    Expression<bool>? excludedFromGroup,
    Expression<String>? note,
    Expression<String>? importedJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'createdAt': createdAt,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (deletedAt != null) 'deletedAt': deletedAt,
      if (seriesId != null) 'seriesId': seriesId,
      if (seq != null) 'seq': seq,
      if (kind != null) 'kind': kind,
      if (xMm != null) 'xMm': xMm,
      if (yMm != null) 'yMm': yMm,
      if (computedZone != null) 'computedZone': computedZone,
      if (signalledZone != null) 'signalledZone': signalledZone,
      if (windMoa != null) 'windMoa': windMoa,
      if (elevMoa != null) 'elevMoa': elevMoa,
      if (call != null) 'call': call,
      if (excludedFromGroup != null) 'excludedFromGroup': excludedFromGroup,
      if (note != null) 'note': note,
      if (importedJson != null) 'importedJson': importedJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShotsCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<String>? seriesId,
    Value<int>? seq,
    Value<ShotKind>? kind,
    Value<double?>? xMm,
    Value<double?>? yMm,
    Value<String?>? computedZone,
    Value<String?>? signalledZone,
    Value<double?>? windMoa,
    Value<double?>? elevMoa,
    Value<ShotCall?>? call,
    Value<bool>? excludedFromGroup,
    Value<String>? note,
    Value<String?>? importedJson,
    Value<int>? rowid,
  }) {
    return ShotsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      seriesId: seriesId ?? this.seriesId,
      seq: seq ?? this.seq,
      kind: kind ?? this.kind,
      xMm: xMm ?? this.xMm,
      yMm: yMm ?? this.yMm,
      computedZone: computedZone ?? this.computedZone,
      signalledZone: signalledZone ?? this.signalledZone,
      windMoa: windMoa ?? this.windMoa,
      elevMoa: elevMoa ?? this.elevMoa,
      call: call ?? this.call,
      excludedFromGroup: excludedFromGroup ?? this.excludedFromGroup,
      note: note ?? this.note,
      importedJson: importedJson ?? this.importedJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['createdAt'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deletedAt'] = Variable<int>(deletedAt.value);
    }
    if (seriesId.present) {
      map['seriesId'] = Variable<String>(seriesId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ShotsTable.$converterkind.toSql(kind.value),
      );
    }
    if (xMm.present) {
      map['xMm'] = Variable<double>(xMm.value);
    }
    if (yMm.present) {
      map['yMm'] = Variable<double>(yMm.value);
    }
    if (computedZone.present) {
      map['computedZone'] = Variable<String>(computedZone.value);
    }
    if (signalledZone.present) {
      map['signalledZone'] = Variable<String>(signalledZone.value);
    }
    if (windMoa.present) {
      map['windMoa'] = Variable<double>(windMoa.value);
    }
    if (elevMoa.present) {
      map['elevMoa'] = Variable<double>(elevMoa.value);
    }
    if (call.present) {
      map['call'] = Variable<String>(
        $ShotsTable.$convertercalln.toSql(call.value),
      );
    }
    if (excludedFromGroup.present) {
      map['excludedFromGroup'] = Variable<bool>(excludedFromGroup.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (importedJson.present) {
      map['importedJson'] = Variable<String>(importedJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ShotsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('seriesId: $seriesId, ')
          ..write('seq: $seq, ')
          ..write('kind: $kind, ')
          ..write('xMm: $xMm, ')
          ..write('yMm: $yMm, ')
          ..write('computedZone: $computedZone, ')
          ..write('signalledZone: $signalledZone, ')
          ..write('windMoa: $windMoa, ')
          ..write('elevMoa: $elevMoa, ')
          ..write('call: $call, ')
          ..write('excludedFromGroup: $excludedFromGroup, ')
          ..write('note: $note, ')
          ..write('importedJson: $importedJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'valueJson',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updatedAt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('valueJson')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['valueJson']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    if (data.containsKey('updatedAt')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updatedAt']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valueJson'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updatedAt'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String valueJson;
  final int updatedAt;
  const SettingRow({
    required this.key,
    required this.valueJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['valueJson'] = Variable<String>(valueJson);
    map['updatedAt'] = Variable<int>(updatedAt);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SettingRow copyWith({String? key, String? valueJson, int? updatedAt}) =>
      SettingRow(
        key: key ?? this.key,
        valueJson: valueJson ?? this.valueJson,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SettingRow copyWithCompanion(AppSettingsTableCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingRow &&
          other.key == this.key &&
          other.valueJson == this.valueJson &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsTableCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String key,
    required String valueJson,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson),
       updatedAt = Value(updatedAt);
  static Insertable<SettingRow> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'valueJson': valueJson,
      if (updatedAt != null) 'updatedAt': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['valueJson'] = Variable<String>(valueJson.value);
    }
    if (updatedAt.present) {
      map['updatedAt'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TargetSheetDatabase extends GeneratedDatabase {
  _$TargetSheetDatabase(QueryExecutor e) : super(e);
  $TargetSheetDatabaseManager get managers => $TargetSheetDatabaseManager(this);
  late final $RiflesTable rifles = $RiflesTable(this);
  late final $AmmunitionTableTable ammunitionTable = $AmmunitionTableTable(
    this,
  );
  late final $SeriesTableTable seriesTable = $SeriesTableTable(this);
  late final $SightRecordsTable sightRecords = $SightRecordsTable(this);
  late final $ShotsTable shots = $ShotsTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final Index shotsSeriesId = Index(
    'shots_series_id',
    'CREATE INDEX shots_series_id ON shots (seriesId)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    rifles,
    ammunitionTable,
    seriesTable,
    sightRecords,
    shots,
    appSettingsTable,
    shotsSeriesId,
  ];
}

typedef $$RiflesTableCreateCompanionBuilder =
    RiflesCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String name,
      Value<int> clicksPerMoa,
      Value<double> bulletDiameterMm,
      required String notes,
      required int sortOrder,
      Value<int> rowid,
    });
typedef $$RiflesTableUpdateCompanionBuilder =
    RiflesCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> name,
      Value<int> clicksPerMoa,
      Value<double> bulletDiameterMm,
      Value<String> notes,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$RiflesTableReferences
    extends BaseReferences<_$TargetSheetDatabase, $RiflesTable, RifleRow> {
  $$RiflesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SeriesTableTable, List<SeriesRow>>
  _seriesTableRefsTable(_$TargetSheetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.seriesTable,
        aliasName: 'rifles__id__series__rifleId',
      );

  $$SeriesTableTableProcessedTableManager get seriesTableRefs {
    final manager = $$SeriesTableTableTableManager(
      $_db,
      $_db.seriesTable,
    ).filter((f) => f.rifleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_seriesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SightRecordsTable, List<SightRecordRow>>
  _sightRecordsRefsTable(_$TargetSheetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sightRecords,
        aliasName: 'rifles__id__sight_records__rifleId',
      );

  $$SightRecordsTableProcessedTableManager get sightRecordsRefs {
    final manager = $$SightRecordsTableTableManager(
      $_db,
      $_db.sightRecords,
    ).filter((f) => f.rifleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sightRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RiflesTableFilterComposer
    extends Composer<_$TargetSheetDatabase, $RiflesTable> {
  $$RiflesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clicksPerMoa => $composableBuilder(
    column: $table.clicksPerMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bulletDiameterMm => $composableBuilder(
    column: $table.bulletDiameterMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> seriesTableRefs(
    Expression<bool> Function($$SeriesTableTableFilterComposer f) f,
  ) {
    final $$SeriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.rifleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableFilterComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sightRecordsRefs(
    Expression<bool> Function($$SightRecordsTableFilterComposer f) f,
  ) {
    final $$SightRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sightRecords,
      getReferencedColumn: (t) => t.rifleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SightRecordsTableFilterComposer(
            $db: $db,
            $table: $db.sightRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RiflesTableOrderingComposer
    extends Composer<_$TargetSheetDatabase, $RiflesTable> {
  $$RiflesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clicksPerMoa => $composableBuilder(
    column: $table.clicksPerMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bulletDiameterMm => $composableBuilder(
    column: $table.bulletDiameterMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RiflesTableAnnotationComposer
    extends Composer<_$TargetSheetDatabase, $RiflesTable> {
  $$RiflesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get clicksPerMoa => $composableBuilder(
    column: $table.clicksPerMoa,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bulletDiameterMm => $composableBuilder(
    column: $table.bulletDiameterMm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> seriesTableRefs<T extends Object>(
    Expression<T> Function($$SeriesTableTableAnnotationComposer a) f,
  ) {
    final $$SeriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.rifleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sightRecordsRefs<T extends Object>(
    Expression<T> Function($$SightRecordsTableAnnotationComposer a) f,
  ) {
    final $$SightRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sightRecords,
      getReferencedColumn: (t) => t.rifleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SightRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.sightRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RiflesTableTableManager
    extends
        RootTableManager<
          _$TargetSheetDatabase,
          $RiflesTable,
          RifleRow,
          $$RiflesTableFilterComposer,
          $$RiflesTableOrderingComposer,
          $$RiflesTableAnnotationComposer,
          $$RiflesTableCreateCompanionBuilder,
          $$RiflesTableUpdateCompanionBuilder,
          (RifleRow, $$RiflesTableReferences),
          RifleRow,
          PrefetchHooks Function({bool seriesTableRefs, bool sightRecordsRefs})
        > {
  $$RiflesTableTableManager(_$TargetSheetDatabase db, $RiflesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RiflesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RiflesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RiflesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> clicksPerMoa = const Value.absent(),
                Value<double> bulletDiameterMm = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RiflesCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                clicksPerMoa: clicksPerMoa,
                bulletDiameterMm: bulletDiameterMm,
                notes: notes,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                Value<int> clicksPerMoa = const Value.absent(),
                Value<double> bulletDiameterMm = const Value.absent(),
                required String notes,
                required int sortOrder,
                Value<int> rowid = const Value.absent(),
              }) => RiflesCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                clicksPerMoa: clicksPerMoa,
                bulletDiameterMm: bulletDiameterMm,
                notes: notes,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RiflesTable, RifleRow>(table),
                  $$RiflesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({seriesTableRefs = false, sightRecordsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (seriesTableRefs) db.seriesTable,
                    if (sightRecordsRefs) db.sightRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (seriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          RifleRow,
                          $RiflesTable,
                          SeriesRow,
                          $SeriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$RiflesTableReferences
                              ._seriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RiflesTableReferences(
                                db,
                                table,
                                p0,
                              ).seriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'rifleId',
                          typedResults: items,
                        ),
                      if (sightRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          RifleRow,
                          $RiflesTable,
                          SightRecordRow,
                          $SightRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RiflesTableReferences
                              ._sightRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RiflesTableReferences(
                                db,
                                table,
                                p0,
                              ).sightRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'rifleId',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RiflesTableProcessedTableManager =
    ProcessedTableManager<
      _$TargetSheetDatabase,
      $RiflesTable,
      RifleRow,
      $$RiflesTableFilterComposer,
      $$RiflesTableOrderingComposer,
      $$RiflesTableAnnotationComposer,
      $$RiflesTableCreateCompanionBuilder,
      $$RiflesTableUpdateCompanionBuilder,
      (RifleRow, $$RiflesTableReferences),
      RifleRow,
      PrefetchHooks Function({bool seriesTableRefs, bool sightRecordsRefs})
    >;
typedef $$AmmunitionTableTableCreateCompanionBuilder =
    AmmunitionTableCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String name,
      required String notes,
      Value<int> rowid,
    });
typedef $$AmmunitionTableTableUpdateCompanionBuilder =
    AmmunitionTableCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> name,
      Value<String> notes,
      Value<int> rowid,
    });

final class $$AmmunitionTableTableReferences
    extends
        BaseReferences<
          _$TargetSheetDatabase,
          $AmmunitionTableTable,
          AmmunitionRow
        > {
  $$AmmunitionTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$SeriesTableTable, List<SeriesRow>>
  _seriesTableRefsTable(_$TargetSheetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.seriesTable,
        aliasName: 'ammunition__id__series__ammunitionId',
      );

  $$SeriesTableTableProcessedTableManager get seriesTableRefs {
    final manager = $$SeriesTableTableTableManager(
      $_db,
      $_db.seriesTable,
    ).filter((f) => f.ammunitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_seriesTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SightRecordsTable, List<SightRecordRow>>
  _sightRecordsRefsTable(_$TargetSheetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sightRecords,
        aliasName: 'ammunition__id__sight_records__ammunitionId',
      );

  $$SightRecordsTableProcessedTableManager get sightRecordsRefs {
    final manager = $$SightRecordsTableTableManager(
      $_db,
      $_db.sightRecords,
    ).filter((f) => f.ammunitionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sightRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AmmunitionTableTableFilterComposer
    extends Composer<_$TargetSheetDatabase, $AmmunitionTableTable> {
  $$AmmunitionTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> seriesTableRefs(
    Expression<bool> Function($$SeriesTableTableFilterComposer f) f,
  ) {
    final $$SeriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.ammunitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableFilterComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sightRecordsRefs(
    Expression<bool> Function($$SightRecordsTableFilterComposer f) f,
  ) {
    final $$SightRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sightRecords,
      getReferencedColumn: (t) => t.ammunitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SightRecordsTableFilterComposer(
            $db: $db,
            $table: $db.sightRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AmmunitionTableTableOrderingComposer
    extends Composer<_$TargetSheetDatabase, $AmmunitionTableTable> {
  $$AmmunitionTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AmmunitionTableTableAnnotationComposer
    extends Composer<_$TargetSheetDatabase, $AmmunitionTableTable> {
  $$AmmunitionTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  Expression<T> seriesTableRefs<T extends Object>(
    Expression<T> Function($$SeriesTableTableAnnotationComposer a) f,
  ) {
    final $$SeriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.ammunitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sightRecordsRefs<T extends Object>(
    Expression<T> Function($$SightRecordsTableAnnotationComposer a) f,
  ) {
    final $$SightRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sightRecords,
      getReferencedColumn: (t) => t.ammunitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SightRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.sightRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AmmunitionTableTableTableManager
    extends
        RootTableManager<
          _$TargetSheetDatabase,
          $AmmunitionTableTable,
          AmmunitionRow,
          $$AmmunitionTableTableFilterComposer,
          $$AmmunitionTableTableOrderingComposer,
          $$AmmunitionTableTableAnnotationComposer,
          $$AmmunitionTableTableCreateCompanionBuilder,
          $$AmmunitionTableTableUpdateCompanionBuilder,
          (AmmunitionRow, $$AmmunitionTableTableReferences),
          AmmunitionRow,
          PrefetchHooks Function({bool seriesTableRefs, bool sightRecordsRefs})
        > {
  $$AmmunitionTableTableTableManager(
    _$TargetSheetDatabase db,
    $AmmunitionTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AmmunitionTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AmmunitionTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AmmunitionTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AmmunitionTableCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String name,
                required String notes,
                Value<int> rowid = const Value.absent(),
              }) => AmmunitionTableCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AmmunitionTableTable, AmmunitionRow>(table),
                  $$AmmunitionTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({seriesTableRefs = false, sightRecordsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (seriesTableRefs) db.seriesTable,
                    if (sightRecordsRefs) db.sightRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (seriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          AmmunitionRow,
                          $AmmunitionTableTable,
                          SeriesRow,
                          $SeriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$AmmunitionTableTableReferences
                              ._seriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AmmunitionTableTableReferences(
                                db,
                                table,
                                p0,
                              ).seriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ammunitionId',
                          typedResults: items,
                        ),
                      if (sightRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          AmmunitionRow,
                          $AmmunitionTableTable,
                          SightRecordRow,
                          $SightRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AmmunitionTableTableReferences
                              ._sightRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AmmunitionTableTableReferences(
                                db,
                                table,
                                p0,
                              ).sightRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'ammunitionId',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AmmunitionTableTableProcessedTableManager =
    ProcessedTableManager<
      _$TargetSheetDatabase,
      $AmmunitionTableTable,
      AmmunitionRow,
      $$AmmunitionTableTableFilterComposer,
      $$AmmunitionTableTableOrderingComposer,
      $$AmmunitionTableTableAnnotationComposer,
      $$AmmunitionTableTableCreateCompanionBuilder,
      $$AmmunitionTableTableUpdateCompanionBuilder,
      (AmmunitionRow, $$AmmunitionTableTableReferences),
      AmmunitionRow,
      PrefetchHooks Function({bool seriesTableRefs, bool sightRecordsRefs})
    >;
typedef $$SeriesTableTableCreateCompanionBuilder =
    SeriesTableCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required SeriesStatus status,
      required EntryMode entryMode,
      required int shotAt,
      required String faceId,
      required String faceLabel,
      required int distanceValue,
      required DistanceUnit distanceUnit,
      required TargetSystem targetSystem,
      required double gaugeMm,
      required int clicksPerMoa,
      required int convertibleSighters,
      required int countingShots,
      Value<Conversion?> conversion,
      required bool sightersDone,
      Value<String?> rifleId,
      Value<String?> ammunitionId,
      Value<double?> currentWindMoa,
      Value<double?> currentElevMoa,
      required String aperture,
      required String location,
      required String targetNumber,
      required String title,
      required String notes,
      required String conditionsJson,
      Value<String?> eventId,
      Value<String?> eventStageId,
      Value<int> rowid,
    });
typedef $$SeriesTableTableUpdateCompanionBuilder =
    SeriesTableCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<SeriesStatus> status,
      Value<EntryMode> entryMode,
      Value<int> shotAt,
      Value<String> faceId,
      Value<String> faceLabel,
      Value<int> distanceValue,
      Value<DistanceUnit> distanceUnit,
      Value<TargetSystem> targetSystem,
      Value<double> gaugeMm,
      Value<int> clicksPerMoa,
      Value<int> convertibleSighters,
      Value<int> countingShots,
      Value<Conversion?> conversion,
      Value<bool> sightersDone,
      Value<String?> rifleId,
      Value<String?> ammunitionId,
      Value<double?> currentWindMoa,
      Value<double?> currentElevMoa,
      Value<String> aperture,
      Value<String> location,
      Value<String> targetNumber,
      Value<String> title,
      Value<String> notes,
      Value<String> conditionsJson,
      Value<String?> eventId,
      Value<String?> eventStageId,
      Value<int> rowid,
    });

final class $$SeriesTableTableReferences
    extends
        BaseReferences<_$TargetSheetDatabase, $SeriesTableTable, SeriesRow> {
  $$SeriesTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RiflesTable _rifleIdTable(_$TargetSheetDatabase db) =>
      db.rifles.createAlias('series__rifleId__rifles__id');

  $$RiflesTableProcessedTableManager? get rifleId {
    final $_column = $_itemColumn<String>('rifleId');
    if ($_column == null) return null;
    final manager = $$RiflesTableTableManager(
      $_db,
      $_db.rifles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rifleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AmmunitionTableTable _ammunitionIdTable(_$TargetSheetDatabase db) =>
      db.ammunitionTable.createAlias('series__ammunitionId__ammunition__id');

  $$AmmunitionTableTableProcessedTableManager? get ammunitionId {
    final $_column = $_itemColumn<String>('ammunitionId');
    if ($_column == null) return null;
    final manager = $$AmmunitionTableTableTableManager(
      $_db,
      $_db.ammunitionTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ammunitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SightRecordsTable, List<SightRecordRow>>
  _sightRecordsRefsTable(_$TargetSheetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.sightRecords,
        aliasName: 'series__id__sight_records__sourceSeriesId',
      );

  $$SightRecordsTableProcessedTableManager get sightRecordsRefs {
    final manager = $$SightRecordsTableTableManager(
      $_db,
      $_db.sightRecords,
    ).filter((f) => f.sourceSeriesId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sightRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ShotsTable, List<ShotRow>> _shotsRefsTable(
    _$TargetSheetDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.shots,
    aliasName: 'series__id__shots__seriesId',
  );

  $$ShotsTableProcessedTableManager get shotsRefs {
    final manager = $$ShotsTableTableManager(
      $_db,
      $_db.shots,
    ).filter((f) => f.seriesId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_shotsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SeriesTableTableFilterComposer
    extends Composer<_$TargetSheetDatabase, $SeriesTableTable> {
  $$SeriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SeriesStatus, SeriesStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EntryMode, EntryMode, String> get entryMode =>
      $composableBuilder(
        column: $table.entryMode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get shotAt => $composableBuilder(
    column: $table.shotAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faceId => $composableBuilder(
    column: $table.faceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get faceLabel => $composableBuilder(
    column: $table.faceLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distanceValue => $composableBuilder(
    column: $table.distanceValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DistanceUnit, DistanceUnit, String>
  get distanceUnit => $composableBuilder(
    column: $table.distanceUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<TargetSystem, TargetSystem, String>
  get targetSystem => $composableBuilder(
    column: $table.targetSystem,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get gaugeMm => $composableBuilder(
    column: $table.gaugeMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clicksPerMoa => $composableBuilder(
    column: $table.clicksPerMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get convertibleSighters => $composableBuilder(
    column: $table.convertibleSighters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get countingShots => $composableBuilder(
    column: $table.countingShots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Conversion?, Conversion, String>
  get conversion => $composableBuilder(
    column: $table.conversion,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get sightersDone => $composableBuilder(
    column: $table.sightersDone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentWindMoa => $composableBuilder(
    column: $table.currentWindMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentElevMoa => $composableBuilder(
    column: $table.currentElevMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aperture => $composableBuilder(
    column: $table.aperture,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetNumber => $composableBuilder(
    column: $table.targetNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conditionsJson => $composableBuilder(
    column: $table.conditionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventStageId => $composableBuilder(
    column: $table.eventStageId,
    builder: (column) => ColumnFilters(column),
  );

  $$RiflesTableFilterComposer get rifleId {
    final $$RiflesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rifleId,
      referencedTable: $db.rifles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiflesTableFilterComposer(
            $db: $db,
            $table: $db.rifles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AmmunitionTableTableFilterComposer get ammunitionId {
    final $$AmmunitionTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ammunitionId,
      referencedTable: $db.ammunitionTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AmmunitionTableTableFilterComposer(
            $db: $db,
            $table: $db.ammunitionTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sightRecordsRefs(
    Expression<bool> Function($$SightRecordsTableFilterComposer f) f,
  ) {
    final $$SightRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sightRecords,
      getReferencedColumn: (t) => t.sourceSeriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SightRecordsTableFilterComposer(
            $db: $db,
            $table: $db.sightRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> shotsRefs(
    Expression<bool> Function($$ShotsTableFilterComposer f) f,
  ) {
    final $$ShotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shots,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShotsTableFilterComposer(
            $db: $db,
            $table: $db.shots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeriesTableTableOrderingComposer
    extends Composer<_$TargetSheetDatabase, $SeriesTableTable> {
  $$SeriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryMode => $composableBuilder(
    column: $table.entryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shotAt => $composableBuilder(
    column: $table.shotAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faceId => $composableBuilder(
    column: $table.faceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get faceLabel => $composableBuilder(
    column: $table.faceLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distanceValue => $composableBuilder(
    column: $table.distanceValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distanceUnit => $composableBuilder(
    column: $table.distanceUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetSystem => $composableBuilder(
    column: $table.targetSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gaugeMm => $composableBuilder(
    column: $table.gaugeMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clicksPerMoa => $composableBuilder(
    column: $table.clicksPerMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get convertibleSighters => $composableBuilder(
    column: $table.convertibleSighters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countingShots => $composableBuilder(
    column: $table.countingShots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversion => $composableBuilder(
    column: $table.conversion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sightersDone => $composableBuilder(
    column: $table.sightersDone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentWindMoa => $composableBuilder(
    column: $table.currentWindMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentElevMoa => $composableBuilder(
    column: $table.currentElevMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aperture => $composableBuilder(
    column: $table.aperture,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetNumber => $composableBuilder(
    column: $table.targetNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conditionsJson => $composableBuilder(
    column: $table.conditionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventStageId => $composableBuilder(
    column: $table.eventStageId,
    builder: (column) => ColumnOrderings(column),
  );

  $$RiflesTableOrderingComposer get rifleId {
    final $$RiflesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rifleId,
      referencedTable: $db.rifles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiflesTableOrderingComposer(
            $db: $db,
            $table: $db.rifles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AmmunitionTableTableOrderingComposer get ammunitionId {
    final $$AmmunitionTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ammunitionId,
      referencedTable: $db.ammunitionTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AmmunitionTableTableOrderingComposer(
            $db: $db,
            $table: $db.ammunitionTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SeriesTableTableAnnotationComposer
    extends Composer<_$TargetSheetDatabase, $SeriesTableTable> {
  $$SeriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SeriesStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryMode, String> get entryMode =>
      $composableBuilder(column: $table.entryMode, builder: (column) => column);

  GeneratedColumn<int> get shotAt =>
      $composableBuilder(column: $table.shotAt, builder: (column) => column);

  GeneratedColumn<String> get faceId =>
      $composableBuilder(column: $table.faceId, builder: (column) => column);

  GeneratedColumn<String> get faceLabel =>
      $composableBuilder(column: $table.faceLabel, builder: (column) => column);

  GeneratedColumn<int> get distanceValue => $composableBuilder(
    column: $table.distanceValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DistanceUnit, String> get distanceUnit =>
      $composableBuilder(
        column: $table.distanceUnit,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<TargetSystem, String> get targetSystem =>
      $composableBuilder(
        column: $table.targetSystem,
        builder: (column) => column,
      );

  GeneratedColumn<double> get gaugeMm =>
      $composableBuilder(column: $table.gaugeMm, builder: (column) => column);

  GeneratedColumn<int> get clicksPerMoa => $composableBuilder(
    column: $table.clicksPerMoa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get convertibleSighters => $composableBuilder(
    column: $table.convertibleSighters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get countingShots => $composableBuilder(
    column: $table.countingShots,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Conversion?, String> get conversion =>
      $composableBuilder(
        column: $table.conversion,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get sightersDone => $composableBuilder(
    column: $table.sightersDone,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentWindMoa => $composableBuilder(
    column: $table.currentWindMoa,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentElevMoa => $composableBuilder(
    column: $table.currentElevMoa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aperture =>
      $composableBuilder(column: $table.aperture, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<String> get targetNumber => $composableBuilder(
    column: $table.targetNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get conditionsJson => $composableBuilder(
    column: $table.conditionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<String> get eventStageId => $composableBuilder(
    column: $table.eventStageId,
    builder: (column) => column,
  );

  $$RiflesTableAnnotationComposer get rifleId {
    final $$RiflesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rifleId,
      referencedTable: $db.rifles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiflesTableAnnotationComposer(
            $db: $db,
            $table: $db.rifles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AmmunitionTableTableAnnotationComposer get ammunitionId {
    final $$AmmunitionTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ammunitionId,
      referencedTable: $db.ammunitionTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AmmunitionTableTableAnnotationComposer(
            $db: $db,
            $table: $db.ammunitionTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> sightRecordsRefs<T extends Object>(
    Expression<T> Function($$SightRecordsTableAnnotationComposer a) f,
  ) {
    final $$SightRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sightRecords,
      getReferencedColumn: (t) => t.sourceSeriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SightRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.sightRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> shotsRefs<T extends Object>(
    Expression<T> Function($$ShotsTableAnnotationComposer a) f,
  ) {
    final $$ShotsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.shots,
      getReferencedColumn: (t) => t.seriesId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ShotsTableAnnotationComposer(
            $db: $db,
            $table: $db.shots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SeriesTableTableTableManager
    extends
        RootTableManager<
          _$TargetSheetDatabase,
          $SeriesTableTable,
          SeriesRow,
          $$SeriesTableTableFilterComposer,
          $$SeriesTableTableOrderingComposer,
          $$SeriesTableTableAnnotationComposer,
          $$SeriesTableTableCreateCompanionBuilder,
          $$SeriesTableTableUpdateCompanionBuilder,
          (SeriesRow, $$SeriesTableTableReferences),
          SeriesRow,
          PrefetchHooks Function({
            bool rifleId,
            bool ammunitionId,
            bool sightRecordsRefs,
            bool shotsRefs,
          })
        > {
  $$SeriesTableTableTableManager(
    _$TargetSheetDatabase db,
    $SeriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeriesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeriesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeriesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<SeriesStatus> status = const Value.absent(),
                Value<EntryMode> entryMode = const Value.absent(),
                Value<int> shotAt = const Value.absent(),
                Value<String> faceId = const Value.absent(),
                Value<String> faceLabel = const Value.absent(),
                Value<int> distanceValue = const Value.absent(),
                Value<DistanceUnit> distanceUnit = const Value.absent(),
                Value<TargetSystem> targetSystem = const Value.absent(),
                Value<double> gaugeMm = const Value.absent(),
                Value<int> clicksPerMoa = const Value.absent(),
                Value<int> convertibleSighters = const Value.absent(),
                Value<int> countingShots = const Value.absent(),
                Value<Conversion?> conversion = const Value.absent(),
                Value<bool> sightersDone = const Value.absent(),
                Value<String?> rifleId = const Value.absent(),
                Value<String?> ammunitionId = const Value.absent(),
                Value<double?> currentWindMoa = const Value.absent(),
                Value<double?> currentElevMoa = const Value.absent(),
                Value<String> aperture = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<String> targetNumber = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> conditionsJson = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String?> eventStageId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeriesTableCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                status: status,
                entryMode: entryMode,
                shotAt: shotAt,
                faceId: faceId,
                faceLabel: faceLabel,
                distanceValue: distanceValue,
                distanceUnit: distanceUnit,
                targetSystem: targetSystem,
                gaugeMm: gaugeMm,
                clicksPerMoa: clicksPerMoa,
                convertibleSighters: convertibleSighters,
                countingShots: countingShots,
                conversion: conversion,
                sightersDone: sightersDone,
                rifleId: rifleId,
                ammunitionId: ammunitionId,
                currentWindMoa: currentWindMoa,
                currentElevMoa: currentElevMoa,
                aperture: aperture,
                location: location,
                targetNumber: targetNumber,
                title: title,
                notes: notes,
                conditionsJson: conditionsJson,
                eventId: eventId,
                eventStageId: eventStageId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required SeriesStatus status,
                required EntryMode entryMode,
                required int shotAt,
                required String faceId,
                required String faceLabel,
                required int distanceValue,
                required DistanceUnit distanceUnit,
                required TargetSystem targetSystem,
                required double gaugeMm,
                required int clicksPerMoa,
                required int convertibleSighters,
                required int countingShots,
                Value<Conversion?> conversion = const Value.absent(),
                required bool sightersDone,
                Value<String?> rifleId = const Value.absent(),
                Value<String?> ammunitionId = const Value.absent(),
                Value<double?> currentWindMoa = const Value.absent(),
                Value<double?> currentElevMoa = const Value.absent(),
                required String aperture,
                required String location,
                required String targetNumber,
                required String title,
                required String notes,
                required String conditionsJson,
                Value<String?> eventId = const Value.absent(),
                Value<String?> eventStageId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeriesTableCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                status: status,
                entryMode: entryMode,
                shotAt: shotAt,
                faceId: faceId,
                faceLabel: faceLabel,
                distanceValue: distanceValue,
                distanceUnit: distanceUnit,
                targetSystem: targetSystem,
                gaugeMm: gaugeMm,
                clicksPerMoa: clicksPerMoa,
                convertibleSighters: convertibleSighters,
                countingShots: countingShots,
                conversion: conversion,
                sightersDone: sightersDone,
                rifleId: rifleId,
                ammunitionId: ammunitionId,
                currentWindMoa: currentWindMoa,
                currentElevMoa: currentElevMoa,
                aperture: aperture,
                location: location,
                targetNumber: targetNumber,
                title: title,
                notes: notes,
                conditionsJson: conditionsJson,
                eventId: eventId,
                eventStageId: eventStageId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeriesTableTable, SeriesRow>(table),
                  $$SeriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                rifleId = false,
                ammunitionId = false,
                sightRecordsRefs = false,
                shotsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sightRecordsRefs) db.sightRecords,
                    if (shotsRefs) db.shots,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (rifleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.rifleId,
                                    referencedTable:
                                        $$SeriesTableTableReferences
                                            ._rifleIdTable(db),
                                    referencedColumn:
                                        $$SeriesTableTableReferences
                                            ._rifleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (ammunitionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.ammunitionId,
                                    referencedTable:
                                        $$SeriesTableTableReferences
                                            ._ammunitionIdTable(db),
                                    referencedColumn:
                                        $$SeriesTableTableReferences
                                            ._ammunitionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sightRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          SeriesRow,
                          $SeriesTableTable,
                          SightRecordRow,
                          $SightRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SeriesTableTableReferences
                              ._sightRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SeriesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).sightRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'sourceSeriesId',
                          typedResults: items,
                        ),
                      if (shotsRefs)
                        await $_getPrefetchedDataByColumns<
                          SeriesRow,
                          $SeriesTableTable,
                          ShotRow,
                          $ShotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SeriesTableTableReferences
                              ._shotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SeriesTableTableReferences(
                                db,
                                table,
                                p0,
                              ).shotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'seriesId',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SeriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$TargetSheetDatabase,
      $SeriesTableTable,
      SeriesRow,
      $$SeriesTableTableFilterComposer,
      $$SeriesTableTableOrderingComposer,
      $$SeriesTableTableAnnotationComposer,
      $$SeriesTableTableCreateCompanionBuilder,
      $$SeriesTableTableUpdateCompanionBuilder,
      (SeriesRow, $$SeriesTableTableReferences),
      SeriesRow,
      PrefetchHooks Function({
        bool rifleId,
        bool ammunitionId,
        bool sightRecordsRefs,
        bool shotsRefs,
      })
    >;
typedef $$SightRecordsTableCreateCompanionBuilder =
    SightRecordsCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String rifleId,
      Value<String?> ammunitionId,
      required int distanceValue,
      required DistanceUnit distanceUnit,
      required double elevationMoa,
      Value<double> windZeroMoa,
      required String aperture,
      required String note,
      Value<String?> sourceSeriesId,
      required int recordedAt,
      Value<int> rowid,
    });
typedef $$SightRecordsTableUpdateCompanionBuilder =
    SightRecordsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> rifleId,
      Value<String?> ammunitionId,
      Value<int> distanceValue,
      Value<DistanceUnit> distanceUnit,
      Value<double> elevationMoa,
      Value<double> windZeroMoa,
      Value<String> aperture,
      Value<String> note,
      Value<String?> sourceSeriesId,
      Value<int> recordedAt,
      Value<int> rowid,
    });

final class $$SightRecordsTableReferences
    extends
        BaseReferences<
          _$TargetSheetDatabase,
          $SightRecordsTable,
          SightRecordRow
        > {
  $$SightRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RiflesTable _rifleIdTable(_$TargetSheetDatabase db) =>
      db.rifles.createAlias('sight_records__rifleId__rifles__id');

  $$RiflesTableProcessedTableManager get rifleId {
    final $_column = $_itemColumn<String>('rifleId')!;

    final manager = $$RiflesTableTableManager(
      $_db,
      $_db.rifles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rifleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AmmunitionTableTable _ammunitionIdTable(_$TargetSheetDatabase db) =>
      db.ammunitionTable.createAlias(
        'sight_records__ammunitionId__ammunition__id',
      );

  $$AmmunitionTableTableProcessedTableManager? get ammunitionId {
    final $_column = $_itemColumn<String>('ammunitionId');
    if ($_column == null) return null;
    final manager = $$AmmunitionTableTableTableManager(
      $_db,
      $_db.ammunitionTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ammunitionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SeriesTableTable _sourceSeriesIdTable(_$TargetSheetDatabase db) =>
      db.seriesTable.createAlias('sight_records__sourceSeriesId__series__id');

  $$SeriesTableTableProcessedTableManager? get sourceSeriesId {
    final $_column = $_itemColumn<String>('sourceSeriesId');
    if ($_column == null) return null;
    final manager = $$SeriesTableTableTableManager(
      $_db,
      $_db.seriesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceSeriesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SightRecordsTableFilterComposer
    extends Composer<_$TargetSheetDatabase, $SightRecordsTable> {
  $$SightRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get distanceValue => $composableBuilder(
    column: $table.distanceValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DistanceUnit, DistanceUnit, String>
  get distanceUnit => $composableBuilder(
    column: $table.distanceUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get elevationMoa => $composableBuilder(
    column: $table.elevationMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get windZeroMoa => $composableBuilder(
    column: $table.windZeroMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aperture => $composableBuilder(
    column: $table.aperture,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RiflesTableFilterComposer get rifleId {
    final $$RiflesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rifleId,
      referencedTable: $db.rifles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiflesTableFilterComposer(
            $db: $db,
            $table: $db.rifles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AmmunitionTableTableFilterComposer get ammunitionId {
    final $$AmmunitionTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ammunitionId,
      referencedTable: $db.ammunitionTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AmmunitionTableTableFilterComposer(
            $db: $db,
            $table: $db.ammunitionTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SeriesTableTableFilterComposer get sourceSeriesId {
    final $$SeriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceSeriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableFilterComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SightRecordsTableOrderingComposer
    extends Composer<_$TargetSheetDatabase, $SightRecordsTable> {
  $$SightRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get distanceValue => $composableBuilder(
    column: $table.distanceValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distanceUnit => $composableBuilder(
    column: $table.distanceUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationMoa => $composableBuilder(
    column: $table.elevationMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get windZeroMoa => $composableBuilder(
    column: $table.windZeroMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aperture => $composableBuilder(
    column: $table.aperture,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RiflesTableOrderingComposer get rifleId {
    final $$RiflesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rifleId,
      referencedTable: $db.rifles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiflesTableOrderingComposer(
            $db: $db,
            $table: $db.rifles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AmmunitionTableTableOrderingComposer get ammunitionId {
    final $$AmmunitionTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ammunitionId,
      referencedTable: $db.ammunitionTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AmmunitionTableTableOrderingComposer(
            $db: $db,
            $table: $db.ammunitionTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SeriesTableTableOrderingComposer get sourceSeriesId {
    final $$SeriesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceSeriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableOrderingComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SightRecordsTableAnnotationComposer
    extends Composer<_$TargetSheetDatabase, $SightRecordsTable> {
  $$SightRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get distanceValue => $composableBuilder(
    column: $table.distanceValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DistanceUnit, String> get distanceUnit =>
      $composableBuilder(
        column: $table.distanceUnit,
        builder: (column) => column,
      );

  GeneratedColumn<double> get elevationMoa => $composableBuilder(
    column: $table.elevationMoa,
    builder: (column) => column,
  );

  GeneratedColumn<double> get windZeroMoa => $composableBuilder(
    column: $table.windZeroMoa,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aperture =>
      $composableBuilder(column: $table.aperture, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  $$RiflesTableAnnotationComposer get rifleId {
    final $$RiflesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rifleId,
      referencedTable: $db.rifles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RiflesTableAnnotationComposer(
            $db: $db,
            $table: $db.rifles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AmmunitionTableTableAnnotationComposer get ammunitionId {
    final $$AmmunitionTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ammunitionId,
      referencedTable: $db.ammunitionTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AmmunitionTableTableAnnotationComposer(
            $db: $db,
            $table: $db.ammunitionTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SeriesTableTableAnnotationComposer get sourceSeriesId {
    final $$SeriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceSeriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SightRecordsTableTableManager
    extends
        RootTableManager<
          _$TargetSheetDatabase,
          $SightRecordsTable,
          SightRecordRow,
          $$SightRecordsTableFilterComposer,
          $$SightRecordsTableOrderingComposer,
          $$SightRecordsTableAnnotationComposer,
          $$SightRecordsTableCreateCompanionBuilder,
          $$SightRecordsTableUpdateCompanionBuilder,
          (SightRecordRow, $$SightRecordsTableReferences),
          SightRecordRow,
          PrefetchHooks Function({
            bool rifleId,
            bool ammunitionId,
            bool sourceSeriesId,
          })
        > {
  $$SightRecordsTableTableManager(
    _$TargetSheetDatabase db,
    $SightRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SightRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SightRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SightRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> rifleId = const Value.absent(),
                Value<String?> ammunitionId = const Value.absent(),
                Value<int> distanceValue = const Value.absent(),
                Value<DistanceUnit> distanceUnit = const Value.absent(),
                Value<double> elevationMoa = const Value.absent(),
                Value<double> windZeroMoa = const Value.absent(),
                Value<String> aperture = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> sourceSeriesId = const Value.absent(),
                Value<int> recordedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SightRecordsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rifleId: rifleId,
                ammunitionId: ammunitionId,
                distanceValue: distanceValue,
                distanceUnit: distanceUnit,
                elevationMoa: elevationMoa,
                windZeroMoa: windZeroMoa,
                aperture: aperture,
                note: note,
                sourceSeriesId: sourceSeriesId,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String rifleId,
                Value<String?> ammunitionId = const Value.absent(),
                required int distanceValue,
                required DistanceUnit distanceUnit,
                required double elevationMoa,
                Value<double> windZeroMoa = const Value.absent(),
                required String aperture,
                required String note,
                Value<String?> sourceSeriesId = const Value.absent(),
                required int recordedAt,
                Value<int> rowid = const Value.absent(),
              }) => SightRecordsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rifleId: rifleId,
                ammunitionId: ammunitionId,
                distanceValue: distanceValue,
                distanceUnit: distanceUnit,
                elevationMoa: elevationMoa,
                windZeroMoa: windZeroMoa,
                aperture: aperture,
                note: note,
                sourceSeriesId: sourceSeriesId,
                recordedAt: recordedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SightRecordsTable, SightRecordRow>(table),
                  $$SightRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                rifleId = false,
                ammunitionId = false,
                sourceSeriesId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (rifleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.rifleId,
                                    referencedTable:
                                        $$SightRecordsTableReferences
                                            ._rifleIdTable(db),
                                    referencedColumn:
                                        $$SightRecordsTableReferences
                                            ._rifleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (ammunitionId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.ammunitionId,
                                    referencedTable:
                                        $$SightRecordsTableReferences
                                            ._ammunitionIdTable(db),
                                    referencedColumn:
                                        $$SightRecordsTableReferences
                                            ._ammunitionIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (sourceSeriesId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sourceSeriesId,
                                    referencedTable:
                                        $$SightRecordsTableReferences
                                            ._sourceSeriesIdTable(db),
                                    referencedColumn:
                                        $$SightRecordsTableReferences
                                            ._sourceSeriesIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$SightRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$TargetSheetDatabase,
      $SightRecordsTable,
      SightRecordRow,
      $$SightRecordsTableFilterComposer,
      $$SightRecordsTableOrderingComposer,
      $$SightRecordsTableAnnotationComposer,
      $$SightRecordsTableCreateCompanionBuilder,
      $$SightRecordsTableUpdateCompanionBuilder,
      (SightRecordRow, $$SightRecordsTableReferences),
      SightRecordRow,
      PrefetchHooks Function({
        bool rifleId,
        bool ammunitionId,
        bool sourceSeriesId,
      })
    >;
typedef $$ShotsTableCreateCompanionBuilder =
    ShotsCompanion Function({
      required String id,
      required int createdAt,
      required int updatedAt,
      Value<int?> deletedAt,
      required String seriesId,
      required int seq,
      required ShotKind kind,
      Value<double?> xMm,
      Value<double?> yMm,
      Value<String?> computedZone,
      Value<String?> signalledZone,
      Value<double?> windMoa,
      Value<double?> elevMoa,
      Value<ShotCall?> call,
      required bool excludedFromGroup,
      required String note,
      Value<String?> importedJson,
      Value<int> rowid,
    });
typedef $$ShotsTableUpdateCompanionBuilder =
    ShotsCompanion Function({
      Value<String> id,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int?> deletedAt,
      Value<String> seriesId,
      Value<int> seq,
      Value<ShotKind> kind,
      Value<double?> xMm,
      Value<double?> yMm,
      Value<String?> computedZone,
      Value<String?> signalledZone,
      Value<double?> windMoa,
      Value<double?> elevMoa,
      Value<ShotCall?> call,
      Value<bool> excludedFromGroup,
      Value<String> note,
      Value<String?> importedJson,
      Value<int> rowid,
    });

final class $$ShotsTableReferences
    extends BaseReferences<_$TargetSheetDatabase, $ShotsTable, ShotRow> {
  $$ShotsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SeriesTableTable _seriesIdTable(_$TargetSheetDatabase db) =>
      db.seriesTable.createAlias('shots__seriesId__series__id');

  $$SeriesTableTableProcessedTableManager get seriesId {
    final $_column = $_itemColumn<String>('seriesId')!;

    final manager = $$SeriesTableTableTableManager(
      $_db,
      $_db.seriesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_seriesIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ShotsTableFilterComposer
    extends Composer<_$TargetSheetDatabase, $ShotsTable> {
  $$ShotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ShotKind, ShotKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get xMm => $composableBuilder(
    column: $table.xMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get yMm => $composableBuilder(
    column: $table.yMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get computedZone => $composableBuilder(
    column: $table.computedZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signalledZone => $composableBuilder(
    column: $table.signalledZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get windMoa => $composableBuilder(
    column: $table.windMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevMoa => $composableBuilder(
    column: $table.elevMoa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ShotCall?, ShotCall, String> get call =>
      $composableBuilder(
        column: $table.call,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get excludedFromGroup => $composableBuilder(
    column: $table.excludedFromGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importedJson => $composableBuilder(
    column: $table.importedJson,
    builder: (column) => ColumnFilters(column),
  );

  $$SeriesTableTableFilterComposer get seriesId {
    final $$SeriesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableFilterComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShotsTableOrderingComposer
    extends Composer<_$TargetSheetDatabase, $ShotsTable> {
  $$ShotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get xMm => $composableBuilder(
    column: $table.xMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get yMm => $composableBuilder(
    column: $table.yMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get computedZone => $composableBuilder(
    column: $table.computedZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signalledZone => $composableBuilder(
    column: $table.signalledZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get windMoa => $composableBuilder(
    column: $table.windMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevMoa => $composableBuilder(
    column: $table.elevMoa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get call => $composableBuilder(
    column: $table.call,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excludedFromGroup => $composableBuilder(
    column: $table.excludedFromGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importedJson => $composableBuilder(
    column: $table.importedJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$SeriesTableTableOrderingComposer get seriesId {
    final $$SeriesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableOrderingComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShotsTableAnnotationComposer
    extends Composer<_$TargetSheetDatabase, $ShotsTable> {
  $$ShotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ShotKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<double> get xMm =>
      $composableBuilder(column: $table.xMm, builder: (column) => column);

  GeneratedColumn<double> get yMm =>
      $composableBuilder(column: $table.yMm, builder: (column) => column);

  GeneratedColumn<String> get computedZone => $composableBuilder(
    column: $table.computedZone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signalledZone => $composableBuilder(
    column: $table.signalledZone,
    builder: (column) => column,
  );

  GeneratedColumn<double> get windMoa =>
      $composableBuilder(column: $table.windMoa, builder: (column) => column);

  GeneratedColumn<double> get elevMoa =>
      $composableBuilder(column: $table.elevMoa, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ShotCall?, String> get call =>
      $composableBuilder(column: $table.call, builder: (column) => column);

  GeneratedColumn<bool> get excludedFromGroup => $composableBuilder(
    column: $table.excludedFromGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get importedJson => $composableBuilder(
    column: $table.importedJson,
    builder: (column) => column,
  );

  $$SeriesTableTableAnnotationComposer get seriesId {
    final $$SeriesTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.seriesId,
      referencedTable: $db.seriesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SeriesTableTableAnnotationComposer(
            $db: $db,
            $table: $db.seriesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ShotsTableTableManager
    extends
        RootTableManager<
          _$TargetSheetDatabase,
          $ShotsTable,
          ShotRow,
          $$ShotsTableFilterComposer,
          $$ShotsTableOrderingComposer,
          $$ShotsTableAnnotationComposer,
          $$ShotsTableCreateCompanionBuilder,
          $$ShotsTableUpdateCompanionBuilder,
          (ShotRow, $$ShotsTableReferences),
          ShotRow,
          PrefetchHooks Function({bool seriesId})
        > {
  $$ShotsTableTableManager(_$TargetSheetDatabase db, $ShotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> seriesId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<ShotKind> kind = const Value.absent(),
                Value<double?> xMm = const Value.absent(),
                Value<double?> yMm = const Value.absent(),
                Value<String?> computedZone = const Value.absent(),
                Value<String?> signalledZone = const Value.absent(),
                Value<double?> windMoa = const Value.absent(),
                Value<double?> elevMoa = const Value.absent(),
                Value<ShotCall?> call = const Value.absent(),
                Value<bool> excludedFromGroup = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> importedJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShotsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                seriesId: seriesId,
                seq: seq,
                kind: kind,
                xMm: xMm,
                yMm: yMm,
                computedZone: computedZone,
                signalledZone: signalledZone,
                windMoa: windMoa,
                elevMoa: elevMoa,
                call: call,
                excludedFromGroup: excludedFromGroup,
                note: note,
                importedJson: importedJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                required String seriesId,
                required int seq,
                required ShotKind kind,
                Value<double?> xMm = const Value.absent(),
                Value<double?> yMm = const Value.absent(),
                Value<String?> computedZone = const Value.absent(),
                Value<String?> signalledZone = const Value.absent(),
                Value<double?> windMoa = const Value.absent(),
                Value<double?> elevMoa = const Value.absent(),
                Value<ShotCall?> call = const Value.absent(),
                required bool excludedFromGroup,
                required String note,
                Value<String?> importedJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShotsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                seriesId: seriesId,
                seq: seq,
                kind: kind,
                xMm: xMm,
                yMm: yMm,
                computedZone: computedZone,
                signalledZone: signalledZone,
                windMoa: windMoa,
                elevMoa: elevMoa,
                call: call,
                excludedFromGroup: excludedFromGroup,
                note: note,
                importedJson: importedJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShotsTable, ShotRow>(table),
                  $$ShotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({seriesId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (seriesId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.seriesId,
                                referencedTable: $$ShotsTableReferences
                                    ._seriesIdTable(db),
                                referencedColumn: $$ShotsTableReferences
                                    ._seriesIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ShotsTableProcessedTableManager =
    ProcessedTableManager<
      _$TargetSheetDatabase,
      $ShotsTable,
      ShotRow,
      $$ShotsTableFilterComposer,
      $$ShotsTableOrderingComposer,
      $$ShotsTableAnnotationComposer,
      $$ShotsTableCreateCompanionBuilder,
      $$ShotsTableUpdateCompanionBuilder,
      (ShotRow, $$ShotsTableReferences),
      ShotRow,
      PrefetchHooks Function({bool seriesId})
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String key,
      required String valueJson,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$TargetSheetDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$TargetSheetDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$TargetSheetDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$TargetSheetDatabase,
          $AppSettingsTableTable,
          SettingRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<
              _$TargetSheetDatabase,
              $AppSettingsTableTable,
              SettingRow
            >,
          ),
          SettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$TargetSheetDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                key: key,
                valueJson: valueJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, SettingRow>(table),
                  BaseReferences<
                    _$TargetSheetDatabase,
                    $AppSettingsTableTable,
                    SettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$TargetSheetDatabase,
      $AppSettingsTableTable,
      SettingRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<
          _$TargetSheetDatabase,
          $AppSettingsTableTable,
          SettingRow
        >,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $TargetSheetDatabaseManager {
  final _$TargetSheetDatabase _db;
  $TargetSheetDatabaseManager(this._db);
  $$RiflesTableTableManager get rifles =>
      $$RiflesTableTableManager(_db, _db.rifles);
  $$AmmunitionTableTableTableManager get ammunitionTable =>
      $$AmmunitionTableTableTableManager(_db, _db.ammunitionTable);
  $$SeriesTableTableTableManager get seriesTable =>
      $$SeriesTableTableTableManager(_db, _db.seriesTable);
  $$SightRecordsTableTableManager get sightRecords =>
      $$SightRecordsTableTableManager(_db, _db.sightRecords);
  $$ShotsTableTableManager get shots =>
      $$ShotsTableTableManager(_db, _db.shots);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
}
