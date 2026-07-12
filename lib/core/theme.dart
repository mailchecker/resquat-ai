import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF2E7D6B);
  static const Color danger = Color(0xFFD9534F);
  static const Color warning = Color(0xFFE0A030);
  static const Color safe = Color(0xFF3FA34D);

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: primary,
      brightness: Brightness.light,
      appBarTheme: const AppBarTheme(centerTitle: true),
      cardTheme: CardTheme(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
