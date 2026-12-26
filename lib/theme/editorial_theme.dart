import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Editorial luxury architectural palette inspired by warm travertine,
/// deep bronze gates, twilight concrete, and limestone courtyards.
abstract final class EditorialColors {
  static const Color obsidian = Color(0xFF0E0C0A);
  static const Color espresso = Color(0xFF15120F);
  static const Color charcoal = Color(0xFF1D1915);
  static const Color slateWarm = Color(0xFF28231D);

  static const Color limestone = Color(0xFFF4EFE6);
  static const Color ivory = Color(0xFFFAF7F2);
  static const Color travertine = Color(0xFFE6DCCB);
  static const Color sandMuted = Color(0xFFB6AA99);
  static const Color stone = Color(0xFF8C8174);

  static const Color bronze = Color(0xFFC49B63);
  static const Color bronzeLight = Color(0xFFDFBE8B);
  static const Color bronzeDark = Color(0xFF8D6B3D);

  static const Color emerald = Color(0xFF3E8E6C);
  static const Color amber = Color(0xFFD08D3B);
  static const Color crimson = Color(0xFFB8564B);

  static const Color glassFill = Color(0x6B120F0C);
  static const Color glassBorder = Color(0x2EF4EFE6);
  static const Color hairlineDark = Color(0x24F4EFE6);
  static const Color hairlineLight = Color(0x2015120F);
}

abstract final class EditorialTheme {
  static ThemeData dark() {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    final colorScheme = const ColorScheme.dark(
      primary: EditorialColors.bronze,
      onPrimary: EditorialColors.obsidian,
      secondary: EditorialColors.bronzeLight,
      onSecondary: EditorialColors.obsidian,
      surface: EditorialColors.espresso,
      onSurface: EditorialColors.ivory,
      error: EditorialColors.crimson,
      onError: EditorialColors.ivory,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: EditorialColors.obsidian,
      textTheme: baseText.copyWith(
        displayLarge: displayStyle(68, height: 0.94, letterSpacing: 1.4),
        displayMedium: displayStyle(48, height: 0.98, letterSpacing: 1.0),
        displaySmall: displayStyle(34, height: 1.04, letterSpacing: 0.8),
        headlineLarge: displayStyle(28, height: 1.08, letterSpacing: 0.7),
        headlineMedium: displayStyle(22, height: 1.12, letterSpacing: 0.5),
        titleLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: EditorialColors.ivory,
          letterSpacing: -0.2,
        ),
        titleMedium: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: EditorialColors.ivory,
        ),
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          height: 1.62,
          color: EditorialColors.travertine,
        ),
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          height: 1.55,
          color: EditorialColors.sandMuted,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
          color: EditorialColors.ivory,
        ),
        labelSmall: GoogleFonts.plusJakartaSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.8,
          color: EditorialColors.sandMuted,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: EditorialColors.hairlineDark,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EditorialColors.charcoal,
        hintStyle: GoogleFonts.plusJakartaSans(
          color: EditorialColors.stone,
          fontSize: 13.5,
        ),
        labelStyle: GoogleFonts.plusJakartaSans(
          color: EditorialColors.sandMuted,
          fontSize: 12.5,
          letterSpacing: 0.4,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EditorialColors.hairlineDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EditorialColors.hairlineDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EditorialColors.bronze, width: 1.3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EditorialColors.crimson),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: EditorialColors.bronze,
          foregroundColor: EditorialColors.obsidian,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: EditorialColors.ivory,
          side: const BorderSide(color: EditorialColors.glassBorder),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EditorialColors.charcoal,
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: EditorialColors.ivory,
          fontSize: 13.5,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: EditorialColors.glassBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: EditorialColors.espresso,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: EditorialColors.glassBorder),
        ),
      ),
    );
  }

  /// Condensed architectural monograph display heading style.
  static TextStyle displayStyle(
    double size, {
    Color color = EditorialColors.ivory,
    FontWeight weight = FontWeight.w600,
    double height = 0.98,
    double letterSpacing = 0.9,
  }) {
    return GoogleFonts.barlowCondensed(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  /// Monospace-like eyebrow / index label style (e.g., "01 / THRESHOLD").
  static TextStyle eyebrowStyle({
    double size = 11,
    Color color = EditorialColors.bronzeLight,
    double letterSpacing = 2.4,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: FontWeight.w700,
      letterSpacing: letterSpacing,
      color: color,
    );
  }
}
