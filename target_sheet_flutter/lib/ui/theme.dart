/// The three themes (04 §10 and §11). "System" picks light or dark.
library;

import 'package:flutter/material.dart';

final lightTheme = _theme(
  const ColorScheme(
    brightness: Brightness.light,
    // The app's amber, darkened until it reads as text on warm paper.
    primary: Color(0xFF8A5300),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF8A5300),
    onSecondary: Color(0xFFFFFFFF),
    // The fill behind the selected row.
    secondaryContainer: Color(0xFFF2DDB8),
    onSecondaryContainer: Color(0xFF111827),
    error: Color(0xFFA32D2D),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFCEBEB),
    onErrorContainer: Color(0xFF6E1616),
    surface: Color(0xFFF7F2E8),
    onSurface: Color(0xFF111827),
    onSurfaceVariant: Color(0xFF4B5563),
    surfaceContainer: Color(0xFFEDE8DC),
    outline: Color(0xFF6B6355),
    outlineVariant: Color(0xFFD6CFC0),
  ),
  lineWidth: 1,
);

/// Black on white. Roles left out fall back to these, so no greys appear.
final sunlightTheme = _theme(
  const ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF000000),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFF000000),
    onSecondary: Color(0xFFFFFFFF),
    // The fill behind the selected row.
    secondaryContainer: Color(0xFFFFE08A),
    onSecondaryContainer: Color(0xFF000000),
    error: Color(0xFF8B0000),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFFFFF),
    onErrorContainer: Color(0xFF000000),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF000000),
  ),
  lineWidth: 2,
);

final darkTheme = _theme(
  const ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFEF9F27),
    onPrimary: Color(0xFF1B1815),
    secondary: Color(0xFFEF9F27),
    onSecondary: Color(0xFF1B1815),
    // The fill behind the selected row.
    secondaryContainer: Color(0xFF4A3814),
    onSecondaryContainer: Color(0xFFF3EDE1),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF5C1A17),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF1B1815),
    onSurface: Color(0xFFF3EDE1),
    onSurfaceVariant: Color(0xFFCFC6B8),
    surfaceContainer: Color(0xFF282420),
    outline: Color(0xFF9C9284),
    outlineVariant: Color(0xFF4A443C),
  ),
  lineWidth: 1,
);

ThemeData _theme(ColorScheme colors, {required double lineWidth}) {
  const figures = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
  final side = BorderSide(color: colors.outline, width: lineWidth);
  const minimumSize = Size(48, 48);
  // Stadium ends turn a small choice button into an egg.
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  return ThemeData(
    colorScheme: colors,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    textTheme: const TextTheme(
      displayLarge: figures,
      displayMedium: figures,
      displaySmall: figures,
      headlineLarge: figures,
      headlineMedium: figures,
      headlineSmall: figures,
      titleLarge: figures,
      titleMedium: figures,
      titleSmall: figures,
      bodyLarge: figures,
      bodyMedium: figures,
      bodySmall: figures,
      labelLarge: figures,
      labelMedium: figures,
      labelSmall: figures,
    ),
    appBarTheme: AppBarTheme(backgroundColor: colors.surfaceContainer),
    dividerTheme: DividerThemeData(
      color: colors.outlineVariant,
      thickness: lineWidth,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: minimumSize, shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: minimumSize,
        side: side,
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: minimumSize, shape: shape),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      border: OutlineInputBorder(borderSide: side),
      enabledBorder: OutlineInputBorder(borderSide: side),
    ),
  );
}
