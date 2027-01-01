import 'package:flutter/material.dart';

/// WivX brand theme. Primary is the platform's action blue (#0F5FA8).
const _wivxBlue = Color(0xFF0F5FA8);

ThemeData buildWivxTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: _wivxBlue,
    primary: _wivxBlue,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: _wivxBlue,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      filled: true,
      fillColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
