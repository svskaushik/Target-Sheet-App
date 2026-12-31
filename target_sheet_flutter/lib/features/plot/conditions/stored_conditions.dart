import 'dart:convert';

import 'package:targetsheet_core/core.dart';

/// A stored conditions value. Core cannot read a light, mirage or weather name
/// it does not know, so those are set aside here and put back when saving.
final class StoredConditions {
  factory StoredConditions(String json) {
    final map = jsonDecode(json) as Map<String, Object?>;
    final aside = <String, Object?>{};
    void check(String key, List<Enum> values) {
      if (map[key] != null && !values.asNameMap().containsKey(map[key])) {
        aside[key] = map.remove(key);
      }
    }

    check('light', Light.values);
    check('mirage', Mirage.values);
    final weather = map['weather'] as List<Object?>? ?? const [];
    final names = Weather.values.asNameMap();
    final strange = [
      for (final w in weather)
        if (!names.containsKey(w)) w,
    ];
    map['weather'] = [
      for (final w in weather)
        if (names.containsKey(w)) w,
    ];
    return StoredConditions._(Conditions.fromJson(map), aside, strange);
  }

  StoredConditions._(this.known, this._aside, this._weather);

  /// What core can read.
  final Conditions known;
  final Map<String, Object?> _aside;
  final List<Object?> _weather;

  /// [next] as stored. A choice made here replaces one that was set aside.
  String encode(Conditions next) {
    final map = {..._aside, ...next.toJson()};
    if (_weather.isNotEmpty) {
      map['weather'] = [for (final w in next.weather) w.name, ..._weather];
    }
    return jsonEncode(map);
  }
}
