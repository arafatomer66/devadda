import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// DevAdda premium design tokens + light theme.
class AppTheme {
  // Brand palette — indigo → violet, warm coral accent.
  static const Color indigo = Color(0xFF6366F1);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color coral = Color(0xFFFB7185);
  static const Color ink = Color(0xFF0F172A); // slate-900
  static const Color slate = Color(0xFF64748B); // slate-500
  static const Color line = Color(0xFFE7E9F2);
  static const Color canvas = Color(0xFFF6F7FB);

  /// Signature brand gradient used on hero surfaces & primary buttons.
  static const LinearGradient brandGradient = LinearGradient(
    colors: [indigo, violet],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Soft, layered card shadow for a premium float.
  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: ink.withValues(alpha: 0.05),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: ink.withValues(alpha: 0.03),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  /// Deterministic two-tone gradient for an avatar, derived from a seed string.
  static LinearGradient avatarGradient(String seed) {
    const palettes = [
      [Color(0xFF6366F1), Color(0xFF8B5CF6)],
      [Color(0xFF06B6D4), Color(0xFF3B82F6)],
      [Color(0xFFF59E0B), Color(0xFFFB7185)],
      [Color(0xFF10B981), Color(0xFF06B6D4)],
      [Color(0xFFEC4899), Color(0xFF8B5CF6)],
      [Color(0xFF8B5CF6), Color(0xFF6366F1)],
    ];
    final i = seed.codeUnits.fold<int>(0, (a, b) => a + b) % palettes.length;
    return LinearGradient(
      colors: palettes[i],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: indigo,
      brightness: Brightness.light,
      primary: indigo,
      secondary: violet,
      surface: Colors.white,
    );

    final textTheme = GoogleFonts.interTextTheme().apply(
      bodyColor: ink,
      displayColor: ink,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      splashFactory: InkSparkle.splashFactory,
      textTheme: textTheme.copyWith(
        headlineMedium: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.5),
        headlineSmall: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.3),
        titleLarge: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700, color: ink),
        titleMedium: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700, color: ink),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: canvas,
        foregroundColor: ink,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800, fontSize: 22, color: ink),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: TextStyle(color: slate.withValues(alpha: 0.7)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: indigo, width: 1.6),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: line),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFEEF0FB),
        labelStyle: const TextStyle(
            color: indigo, fontSize: 12, fontWeight: FontWeight.w600),
        side: BorderSide.none,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: indigo,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          textStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700, fontSize: 15),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: indigo,
          side: const BorderSide(color: line),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 0,
        height: 68,
        indicatorColor: const Color(0xFFEEF0FB),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1),
    );
  }
}
