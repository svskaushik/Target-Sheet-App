import 'dart:convert';

import 'package:targetsheet_core/core.dart';

import '../db/database.dart';

enum ThemeChoice { system, light, sunlight, dark }

/// One field per `app_settings` key (03 section 2, 05 section 3).
final class AppSettings {
  const AppSettings({
    this.theme = ThemeChoice.system,
    this.quietMode = false,
    this.suggestElevation = true,
    this.suggestWind = false,
    this.leftHanded = false,
    this.keepAwake = true,
    this.haptics = true,
    this.defaultBody,
    this.defaultUnit,
    this.defaultCountingShots = 10,
    this.defaultRifleId,
    this.rulesNoticeSeen = false,
    this.lastExportAt,
    this.seriesSinceExport = 0,
  });

  final ThemeChoice theme;
  final bool quietMode;
  final bool suggestElevation;
  final bool suggestWind;
  final bool leftHanded;
  final bool keepAwake;
  final bool haptics;
  final RuleBody? defaultBody;
  final DistanceUnit? defaultUnit;
  final int defaultCountingShots;
  final String? defaultRifleId;
  final bool rulesNoticeSeen;

  /// UTC.
  final DateTime? lastExportAt;
  final int seriesSinceExport;

  /// Nullable fields take a function, so that `() => null` clears them.
  AppSettings copyWith({
    ThemeChoice? theme,
    bool? quietMode,
    bool? suggestElevation,
    bool? suggestWind,
    bool? leftHanded,
    bool? keepAwake,
    bool? haptics,
    RuleBody? Function()? defaultBody,
    DistanceUnit? Function()? defaultUnit,
    int? defaultCountingShots,
    String? Function()? defaultRifleId,
    bool? rulesNoticeSeen,
    DateTime? Function()? lastExportAt,
    int? seriesSinceExport,
  }) => AppSettings(
    theme: theme ?? this.theme,
    quietMode: quietMode ?? this.quietMode,
    suggestElevation: suggestElevation ?? this.suggestElevation,
    suggestWind: suggestWind ?? this.suggestWind,
    leftHanded: leftHanded ?? this.leftHanded,
    keepAwake: keepAwake ?? this.keepAwake,
    haptics: haptics ?? this.haptics,
    defaultBody: defaultBody == null ? this.defaultBody : defaultBody(),
    defaultUnit: defaultUnit == null ? this.defaultUnit : defaultUnit(),
    defaultCountingShots: defaultCountingShots ?? this.defaultCountingShots,
    defaultRifleId: defaultRifleId == null
        ? this.defaultRifleId
        : defaultRifleId(),
    rulesNoticeSeen: rulesNoticeSeen ?? this.rulesNoticeSeen,
    lastExportAt: lastExportAt == null ? this.lastExportAt : lastExportAt(),
    seriesSinceExport: seriesSinceExport ?? this.seriesSinceExport,
  );

  /// Stored key to JSON value.
  Map<String, Object?> _toJson() => {
    'theme': theme.name,
    'quietMode': quietMode,
    'suggestElevation': suggestElevation,
    'suggestWind': suggestWind,
    'leftHanded': leftHanded,
    'keepAwake': keepAwake,
    'haptics': haptics,
    'defaultBody': defaultBody?.name,
    'defaultUnit': defaultUnit?.name,
    'defaultCountingShots': defaultCountingShots,
    'defaultRifleId': defaultRifleId,
    'rulesNoticeSeen': rulesNoticeSeen,
    'lastExportAt': lastExportAt?.toUtc().toIso8601String(),
    'seriesSinceExport': seriesSinceExport,
  };

  /// A missing key takes its default.
  static AppSettings _fromJson(Map<String, Object?> json) {
    const d = AppSettings();
    final theme = json['theme'] as String?;
    final body = json['defaultBody'] as String?;
    final unit = json['defaultUnit'] as String?;
    final exported = json['lastExportAt'] as String?;
    return AppSettings(
      theme: theme == null ? d.theme : ThemeChoice.values.byName(theme),
      quietMode: json['quietMode'] as bool? ?? d.quietMode,
      suggestElevation: json['suggestElevation'] as bool? ?? d.suggestElevation,
      suggestWind: json['suggestWind'] as bool? ?? d.suggestWind,
      leftHanded: json['leftHanded'] as bool? ?? d.leftHanded,
      keepAwake: json['keepAwake'] as bool? ?? d.keepAwake,
      haptics: json['haptics'] as bool? ?? d.haptics,
      defaultBody: body == null ? null : RuleBody.values.byName(body),
      defaultUnit: unit == null ? null : DistanceUnit.values.byName(unit),
      defaultCountingShots:
          json['defaultCountingShots'] as int? ?? d.defaultCountingShots,
      defaultRifleId: json['defaultRifleId'] as String?,
      rulesNoticeSeen: json['rulesNoticeSeen'] as bool? ?? d.rulesNoticeSeen,
      lastExportAt: exported == null ? null : DateTime.parse(exported),
      seriesSinceExport:
          json['seriesSinceExport'] as int? ?? d.seriesSinceExport,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      jsonEncode(_toJson()) == jsonEncode(other._toJson());

  @override
  int get hashCode => jsonEncode(_toJson()).hashCode;

  @override
  String toString() => 'AppSettings(${_toJson()})';
}

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();
  Future<void> save(AppSettings s);
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db, {DateTime Function()? now})
    : _now = now ?? utcNow;

  final TargetSheetDatabase _db;
  final DateTime Function() _now;

  @override
  Stream<AppSettings> watch() => _db
      .select(_db.appSettingsTable)
      .watch()
      .map(
        (rows) => AppSettings._fromJson({
          for (final r in rows) r.key: jsonDecode(r.valueJson),
        }),
      );

  /// Writes only the keys that changed, so the others keep their updatedAt.
  @override
  Future<void> save(AppSettings s) => _db.transaction(() async {
    final stored = {
      for (final r in await _db.select(_db.appSettingsTable).get())
        r.key: r.valueJson,
    };
    final now = toMillis(_now());
    for (final entry in s._toJson().entries) {
      final value = jsonEncode(entry.value);
      if (stored[entry.key] == value) continue;
      await _db
          .into(_db.appSettingsTable)
          .insertOnConflictUpdate(
            SettingRow(key: entry.key, valueJson: value, updatedAt: now),
          );
    }
  });
}
