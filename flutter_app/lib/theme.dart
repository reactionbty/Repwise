import 'package:flutter/material.dart';
import 'dart:ui' show FontFeature;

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
      onSurfaceVariant: dark ? const Color(0xFFB5B8AF) : const Color(0xFF54584F),
      outlineVariant: dark ? const Color(0xFF363A34) : const Color(0xFFDCE0D7),
      surfaceContainerHighest: dark ? const Color(0xFF2A2D28) : const Color(0xFFE9EDE4),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? ink : const Color(0xFFF5F6F2),
      fontFamily: 'Roboto',
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(backgroundColor: dark ? ink : const Color(0xFFF5F6F2), foregroundColor: scheme.onSurface, elevation: 0, scrolledUnderElevation: 0, centerTitle: false, titleTextStyle: TextStyle(color: scheme.onSurface, fontSize: 20, fontWeight: FontWeight.w700)),
      cardTheme: CardThemeData(color: scheme.surface, elevation: 0, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: BorderSide(color: scheme.outlineVariant))),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 1, space: 16),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: scheme.surface, showDragHandle: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24)))),
      dialogTheme: DialogThemeData(backgroundColor: scheme.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(minimumSize: const Size(48,48), side: BorderSide(color: scheme.outlineVariant), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(minimumSize: const Size(48,48))),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(minimumSize: const Size(48,48))),
      chipTheme: ChipThemeData(backgroundColor: scheme.surfaceContainerHighest, selectedColor: scheme.primaryContainer, side: BorderSide.none, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4)),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -.5),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        bodySmall: TextStyle(fontSize: 12, height: 1.4),
        headlineMedium: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -1),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, fontFeatures: [FontFeature.tabularFigures()]),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      )),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.outlineVariant)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.outlineVariant)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: scheme.primary,width: 2)),
      ),
    );
  }
}
