/// Equality for model fields, looking inside lists and maps.
bool deepEquals(Object? a, Object? b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    return a.keys.every((k) => b.containsKey(k) && deepEquals(a[k], b[k]));
  }
  return a == b;
}

int deepHash(Object? o) {
  if (o is List) return Object.hashAll(o.map(deepHash));
  if (o is Map) {
    return Object.hashAllUnordered(
      o.entries.map((e) => Object.hash(e.key, deepHash(e.value))),
    );
  }
  return o.hashCode;
}
