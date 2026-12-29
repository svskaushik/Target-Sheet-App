/// How sight settings are written and read: elevation as a number, wind as R
/// or L and never signed.
library;

String _number(double v) {
  final text = v.abs().toStringAsFixed(3);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}

String? elevText(double? v) {
  if (v == null) return null;
  final text = _number(v);
  return v < 0 && text != '0' ? '-$text' : text;
}

String? windText(double? v) {
  if (v == null) return null;
  final text = _number(v);
  return text == '0' ? text : '$text${v > 0 ? 'R' : 'L'}';
}

/// Null if [typed] is not a number.
double? parseElev(String typed) {
  final text = typed.replaceAll(',', '.').trim();
  return RegExp(r'^-?(\d+\.?\d*|\.\d+)$').hasMatch(text)
      ? double.parse(text)
      : null;
}

/// Reads `2.5L`, `R 1` or `0`. A number without a side is refused.
double? parseWind(String typed) {
  final match = RegExp(
    r'^([lr]?)\s*(\d+\.?\d*|\.\d+)\s*([lr]?)$',
  ).firstMatch(typed.replaceAll(',', '.').trim().toLowerCase());
  if (match == null) return null;
  final side = '${match[1]}${match[3]}';
  final value = double.parse(match[2]!);
  if (value == 0 && side.length < 2) return 0;
  return switch (side) {
    'r' => value,
    'l' => -value,
    _ => null,
  };
}
