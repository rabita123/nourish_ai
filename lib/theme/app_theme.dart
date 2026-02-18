import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Deep Midnight Navy + Electric Sky Blue ──────────────────────────
  // Background layers
  static const Color bg      = Color(0xFF070C15);
  static const Color surface = Color(0xFF0C1524);
  static const Color card    = Color(0xFF111E30);
  static const Color cardAlt = Color(0xFF172440);

  // Borders
  static const Color border      = Color(0xFF1C2E46);
  static const Color borderLight = Color(0xFF243856);

  // Electric Sky Blue — primary accent
  static const Color accent      = Color(0xFF38BDF8);
  static const Color accentDim   = Color(0xFF0C3D5C);
  static const Color accentGlow  = Color(0x1438BDF8);

  // Indigo — secondary accent
  static const Color accentSecondary    = Color(0xFF818CF8);
  static const Color accentSecondaryDim = Color(0xFF1E1B4B);

  // Text hierarchy
  static const Color textPrimary   = Color(0xFFEFF6FF);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted     = Color(0xFF4A6280);
  static const Color textDim       = Color(0xFF182840);

  // Semantic
  static const Color red    = Color(0xFFF87171);
  static const Color yellow = Color(0xFFFBBF24);
  static const Color blue   = Color(0xFF60A5FA);
  static const Color orange = Color(0xFFFB923C);
  static const Color green  = Color(0xFF34D399);

  // Macro nutrition
  static const Color proteinColor = Color(0xFF34D399); // emerald
  static const Color carbColor    = Color(0xFF38BDF8); // sky / electric blue
  static const Color fatColor     = Color(0xFFFBBF24); // amber
  static const Color fiberColor   = Color(0xFFA78BFA); // violet

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentSecondary,
        surface: surface,
        error: red,
        onPrimary: bg,
        onSecondary: bg,
        onSurface: textPrimary,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w800, fontSize: 34, letterSpacing: -0.8,
        ),
        displayMedium: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w800, fontSize: 28, letterSpacing: -0.5,
        ),
        headlineLarge: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w700, fontSize: 24, letterSpacing: -0.3,
        ),
        headlineMedium: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w700, fontSize: 20,
        ),
        titleLarge: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w700, fontSize: 18,
        ),
        titleMedium: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w600, fontSize: 15,
        ),
        bodyLarge: GoogleFonts.inter(
          color: textSecondary, fontSize: 15, height: 1.6,
        ),
        bodyMedium: GoogleFonts.inter(
          color: textSecondary, fontSize: 14, height: 1.5,
        ),
        bodySmall: GoogleFonts.inter(
          color: textMuted, fontSize: 12, height: 1.4,
        ),
        labelSmall: GoogleFonts.jetBrainsMono(
          color: textMuted, fontSize: 10, letterSpacing: 1.2,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w800, fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: textSecondary, size: 22),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.2),
        unselectedLabelStyle: TextStyle(fontSize: 10),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: GoogleFonts.inter(color: textMuted, fontSize: 14),
        labelStyle: GoogleFonts.inter(color: textMuted, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: bg,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.2),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accent,
          side: const BorderSide(color: borderLight),
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.syne(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: GoogleFonts.syne(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: border, thickness: 1, space: 0,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: accentGlow,
        side: const BorderSide(color: border),
        labelStyle: GoogleFonts.inter(
          fontSize: 12, fontWeight: FontWeight.w500, color: textSecondary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: GoogleFonts.syne(
          color: textPrimary, fontWeight: FontWeight.w700, fontSize: 18,
        ),
        contentTextStyle: GoogleFonts.inter(color: textSecondary, fontSize: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardAlt,
        contentTextStyle: GoogleFonts.inter(color: textPrimary, fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: surface,
      ),
    );
  }
}
