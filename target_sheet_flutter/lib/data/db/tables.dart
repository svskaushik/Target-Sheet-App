// Tables of docs/spec/03-data-model.md section 2. Column names are the spec's.
// Times are UTC milliseconds. Nothing cascades.
import 'package:drift/drift.dart';
import 'package:targetsheet_core/core.dart';

mixin Common on Table {
  TextColumn get id => text()();
  IntColumn get createdAt => integer().named('createdAt')();
  IntColumn get updatedAt => integer().named('updatedAt')();
  IntColumn get deletedAt => integer().named('deletedAt').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('RifleRow')
class Rifles extends Table with Common {
  TextColumn get name => text()();
  IntColumn get clicksPerMoa =>
      integer().named('clicksPerMoa').withDefault(const Constant(4))();
  RealColumn get bulletDiameterMm =>
      real().named('bulletDiameterMm').withDefault(const Constant(7.82))();
  TextColumn get notes => text()();
  IntColumn get sortOrder => integer().named('sortOrder')();
}

@DataClassName('AmmunitionRow')
class AmmunitionTable extends Table with Common {
  @override
  String get tableName => 'ammunition';

  TextColumn get name => text()();
  TextColumn get notes => text()();
}

@DataClassName('SightRecordRow')
class SightRecords extends Table with Common {
  TextColumn get rifleId => text().named('rifleId').references(Rifles, #id)();
  TextColumn get ammunitionId => text()
      .named('ammunitionId')
      .nullable()
      .references(AmmunitionTable, #id)();
  IntColumn get distanceValue => integer().named('distanceValue')();
  TextColumn get distanceUnit =>
      textEnum<DistanceUnit>().named('distanceUnit')();
  RealColumn get elevationMoa => real().named('elevationMoa')();
  RealColumn get windZeroMoa =>
      real().named('windZeroMoa').withDefault(const Constant(0))();
  TextColumn get aperture => text()();
  TextColumn get note => text()();
  TextColumn get sourceSeriesId =>
      text().named('sourceSeriesId').nullable().references(SeriesTable, #id)();
  IntColumn get recordedAt => integer().named('recordedAt')();
}

@DataClassName('SeriesRow')
class SeriesTable extends Table with Common {
  @override
  String get tableName => 'series';

  TextColumn get status => textEnum<SeriesStatus>()();
  TextColumn get entryMode => textEnum<EntryMode>().named('entryMode')();
  IntColumn get shotAt => integer().named('shotAt')();
  TextColumn get faceId => text().named('faceId')();
  TextColumn get faceLabel => text().named('faceLabel')();
  IntColumn get distanceValue => integer().named('distanceValue')();
  TextColumn get distanceUnit =>
      textEnum<DistanceUnit>().named('distanceUnit')();
  TextColumn get targetSystem =>
      textEnum<TargetSystem>().named('targetSystem')();
  RealColumn get gaugeMm => real().named('gaugeMm')();
  IntColumn get clicksPerMoa => integer().named('clicksPerMoa')();
  IntColumn get convertibleSighters => integer().named('convertibleSighters')();
  IntColumn get countingShots => integer().named('countingShots')();
  TextColumn get conversion => textEnum<Conversion>().nullable()();
  BoolColumn get sightersDone => boolean().named('sightersDone')();
  TextColumn get rifleId =>
      text().named('rifleId').nullable().references(Rifles, #id)();
  TextColumn get ammunitionId => text()
      .named('ammunitionId')
      .nullable()
      .references(AmmunitionTable, #id)();
  RealColumn get currentWindMoa => real().named('currentWindMoa').nullable()();
  RealColumn get currentElevMoa => real().named('currentElevMoa').nullable()();
  TextColumn get aperture => text()();
  TextColumn get location => text()();
  TextColumn get targetNumber => text().named('targetNumber')();
  TextColumn get title => text()();
  TextColumn get notes => text()();
  TextColumn get conditionsJson => text().named('conditionsJson')();
  // Unused until v1.1; no foreign key yet.
  TextColumn get eventId => text().named('eventId').nullable()();
  TextColumn get eventStageId => text().named('eventStageId').nullable()();
}

@DataClassName('ShotRow')
@TableIndex(name: 'shots_series_id', columns: {#seriesId})
class Shots extends Table with Common {
  TextColumn get seriesId =>
      text().named('seriesId').references(SeriesTable, #id)();
  IntColumn get seq => integer()();
  TextColumn get kind => textEnum<ShotKind>()();
  RealColumn get xMm => real().named('xMm').nullable()();
  RealColumn get yMm => real().named('yMm').nullable()();
  TextColumn get computedZone => text().named('computedZone').nullable()();
  TextColumn get signalledZone => text().named('signalledZone').nullable()();
  RealColumn get windMoa => real().named('windMoa').nullable()();
  RealColumn get elevMoa => real().named('elevMoa').nullable()();
  TextColumn get call => textEnum<ShotCall>().nullable()();
  BoolColumn get excludedFromGroup => boolean().named('excludedFromGroup')();
  TextColumn get note => text()();
  TextColumn get importedJson => text().named('importedJson').nullable()();

  @override
  List<String> get customConstraints => [
    'CHECK ((xMm IS NULL) = (yMm IS NULL))',
    'CHECK (computedZone IS NOT NULL OR signalledZone IS NOT NULL)',
  ];
}

@DataClassName('SettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get valueJson => text().named('valueJson')();
  IntColumn get updatedAt => integer().named('updatedAt')();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
