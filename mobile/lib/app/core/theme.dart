import 'package:flutter/material.dart';

/// Light theme (the user prefers light mode). Indigo/teal "builder" palette.
class AppTheme {
  static const seed = Color(0xFF4F46E5); // indigo-600

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.primaryContainer.withValues(alpha: 0.4),
        labelStyle: TextStyle(color: scheme.onPrimaryContainer, fontSize: 12),
        side: BorderSide.none,
      ),
    );
  }
}
