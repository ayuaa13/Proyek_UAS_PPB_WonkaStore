import 'package:flutter/material.dart';

class WonkaTheme {
  static const chocolate = Color(0xFF472820);
  static const cocoa = Color(0xFF6D4334);
  static const gold = Color(0xFFC79B5B);
  static const burgundy = Color(0xFF7A3949);
  static const cream = Color(0xFFFAF7F1);
  static const paper = Color(0xFFFFFDF9);
  static const muted = Color(0xFF81766D);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: chocolate,
      brightness: Brightness.light,
      primary: chocolate,
      secondary: gold,
      surface: paper,
      error: const Color(0xFFB74B43),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: cream,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarThemeData(
        backgroundColor: cream,
        foregroundColor: chocolate,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: paper,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFEDE5D9)),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: const Color(0xFFF4EFE7),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: gold, width: 1.4),
        ),
        hintStyle: const TextStyle(color: muted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: chocolate,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: chocolate,
          side: const BorderSide(color: Color(0xFFD8C9B5)),
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF0E8DC),
        selectedColor: const Color(0xFFE9D9BD),
        labelStyle: const TextStyle(color: chocolate, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        side: BorderSide.none,
      ),
      dividerColor: const Color(0xFFEDE5D9),
    );
  }
}
