import 'equality.dart';

enum Light { bright, dull, changing }

enum Weather { hot, warm, cool, cold, rain }

enum Mirage { none, slowLeft, slowRight, fastLeft, fastRight, boiling }

const _known = {
  'v',
  'windFrom',
  'flag',
  'light',
  'weather',
  'mirage',
  'tempC',
  'notes',
};

/// The JSON held in `Series.conditionsJson`
/// (docs/spec/03-data-model.md section 3).
final class Conditions {
  Conditions({
    this.v = 1,
    this.windFrom,
    this.flag,
    this.light,
    List<Weather> weather = const [],
    this.mirage,
    this.tempC,
    this.notes,
    Map<String, Object?> unknown = const {},
  }) : weather = List.unmodifiable(weather),
       unknown = Map.unmodifiable(unknown);

  factory Conditions.fromJson(Map<String, Object?> json) {
    final light = json['light'] as String?;
    final weather = json['weather'] as List<Object?>?;
    final mirage = json['mirage'] as String?;
    return Conditions(
      v: json['v'] as int? ?? 1,
      windFrom: json['windFrom'] as int?,
      flag: json['flag'] as int?,
      light: light == null ? null : Light.values.byName(light),
      weather: [
        for (final w in weather ?? const []) Weather.values.byName(w as String),
      ],
      mirage: mirage == null ? null : Mirage.values.byName(mirage),
      tempC: (json['tempC'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      unknown: {
        for (final e in json.entries)
          if (!_known.contains(e.key)) e.key: e.value,
      },
    );
  }

  final int v;

  /// Clock hour 1 to 12, with the target at 12.
  final int? windFrom;

  /// 0 to 5.
  final int? flag;
  final Light? light;
  final List<Weather> weather;
  final Mirage? mirage;
  final double? tempC;
  final String? notes;

  /// Fields this version does not know, kept when saving.
  final Map<String, Object?> unknown;

  Map<String, Object?> toJson() => {
    ...unknown,
    'v': v,
    'windFrom': ?windFrom,
    'flag': ?flag,
    'light': ?light?.name,
    if (weather.isNotEmpty) 'weather': [for (final w in weather) w.name],
    'mirage': ?mirage?.name,
    'tempC': ?tempC,
    'notes': ?notes,
  };

  /// Nullable fields take a function, so that `() => null` clears them.
  Conditions copyWith({
    int? v,
    int? Function()? windFrom,
    int? Function()? flag,
    Light? Function()? light,
    List<Weather>? weather,
    Mirage? Function()? mirage,
    double? Function()? tempC,
    String? Function()? notes,
  }) => Conditions(
    v: v ?? this.v,
    windFrom: windFrom == null ? this.windFrom : windFrom(),
    flag: flag == null ? this.flag : flag(),
    light: light == null ? this.light : light(),
    weather: weather ?? this.weather,
    mirage: mirage == null ? this.mirage : mirage(),
    tempC: tempC == null ? this.tempC : tempC(),
    notes: notes == null ? this.notes : notes(),
    unknown: unknown,
  );

  @override
  bool operator ==(Object other) =>
      other is Conditions && deepEquals(toJson(), other.toJson());

  @override
  int get hashCode => deepHash(toJson());

  @override
  String toString() => 'Conditions(${toJson()})';
}
