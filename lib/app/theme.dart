import 'package:flutter/material.dart';

ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E), brightness: brightness)
      .copyWith(surface: Color(dark ? 0xFF0F1214 : 0xFFF6F7F7));
  final panel = Color(dark ? 0xFF191D20 : 0xFFFFFFFF);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface, scrolledUnderElevation: 0),
    cardTheme: CardThemeData(
        elevation: 0,
        color: panel,
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        shape: shape),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56), shape: shape)),
    inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none)),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: panel),
    snackBarTheme:
        const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

Color lineColor(String line) => line.startsWith('Kajang')
    ? const Color(0xFF007A3D)
    : const Color(0xFFE5A800);
