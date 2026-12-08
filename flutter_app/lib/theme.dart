import 'package:flutter/material.dart';

abstract final class RepwiseTheme {
  static const accent = Color(0xFFC5F36B);
  static const ink = Color(0xFF121212);
  static const space = 16.0;
  static const radius = 16.0;

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF587B20),
      brightness: brightness,
    ).copyWith(
      primary: dark ? accent : const Color(0xFF48651B),
      onPrimary: dark ? ink : Colors.white,
      surface: dark ? const Color(0xFF1E1E1E) : Colors.white,
      onSurface: dark ? const Color(0xFFF5F5F5) : ink,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? ink : const Color(0xFFF5F6F2),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -1),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      )),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
