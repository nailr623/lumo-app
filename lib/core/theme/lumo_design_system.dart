import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Lumo V2 Premium Design System
class LumoDesign {
  // ===========================================================================
  // 🎨 COLORS
  // ===========================================================================

  // PRIMARY PALETTE
  static const Color primary = Color(0xFF4F46E5);
  static const Color primarySoft = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF3730A3);

  // ACCENT PALETTE
  static const Color accent = Color(0xFF0EA5E9);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // NEUTRAL PALETTE - LIGHT
  static const Color lightBg = Color(0xFFFAFAFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE5E7EB);

  // NEUTRAL PALETTE - DARK
  static const Color darkBg = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);

  // TEXT COLORS
  static const Color textLightPrimary = Color(0xFF111827);
  static const Color textLightSecondary = Color(0xFF6B7280);
  static const Color textDarkPrimary = Color(0xFFF1F5F9);
  static const Color textDarkSecondary = Color(0xFF94A3B8);

  // ===========================================================================
  // 📐 STYLES & SHAPES
  // ===========================================================================

  static const double radiusS = 8.0;
  static const double radiusM = 16.0;
  static const double radiusL = 24.0;
  static const double radiusXL = 32.0;

  static const EdgeInsets paddingPage = EdgeInsets.symmetric(
    horizontal: 24.0,
    vertical: 32.0,
  );

  // ===========================================================================
  // 🌓 THEME DATA FACTORY
  // ===========================================================================

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: accent,
        surface: lightSurface,
        onSurface: textLightPrimary,
        error: error,
        outline: lightBorder,
      ),
      scaffoldBackgroundColor: lightBg,
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: textLightPrimary,
            ),
            displayMedium: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: textLightPrimary,
            ),
            titleLarge: GoogleFonts.outfit(
              fontWeight: FontWeight.w600,
              color: textLightPrimary,
            ),
            bodyLarge: const TextStyle(color: textLightPrimary),
            bodyMedium: const TextStyle(color: textLightSecondary),
          ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        labelStyle: const TextStyle(color: textLightSecondary),
        contentPadding: const EdgeInsets.all(20),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: darkSurface,
        onSurface: textDarkPrimary,
        error: error,
        outline: darkBorder,
      ),
      scaffoldBackgroundColor: darkBg,
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: textDarkPrimary,
            ),
            displayMedium: GoogleFonts.outfit(
              fontWeight: FontWeight.bold,
              color: textDarkPrimary,
            ),
            titleLarge: GoogleFonts.outfit(
              fontWeight: FontWeight.w600,
              color: textDarkPrimary,
            ),
            bodyLarge: const TextStyle(color: textDarkPrimary),
            bodyMedium: const TextStyle(color: textDarkSecondary),
          ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: GoogleFonts.outfit(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        labelStyle: const TextStyle(color: textDarkSecondary),
        contentPadding: const EdgeInsets.all(20),
      ),
    );
  }
}

// ===========================================================================
// 🦕 LEGACY COMPATIBILITY
// ===========================================================================
class LumoColors {
  static const Color background = Color(0xFF0F1115);
  static const Color surface = Color(0xFF181A20);
  static const Color surfaceHighlight = Color(0xFF262A35);
  static const Color primary = LumoDesign.primary;
  static const Color accent = LumoDesign.accent;
  static const Color secondary = LumoDesign.accent;
  static const Color badge = LumoDesign.error;
  static const Color textPrimary = Color(0xFFE0E0E0);
  static const Color textSecondary = Color(0xFFA0A0A0);
  static const Color translationText = Color(0xFFFFD700);
  static const Color dividerLight = Color(0xFF262A35);
  static const Color error = LumoDesign.error;
}

class LumoStyles {
  static final header = GoogleFonts.outfit(
    fontWeight: FontWeight.bold,
    fontSize: 24,
    color: Colors.white,
  );
  static final body = GoogleFonts.inter(fontSize: 14, color: Colors.white70);
  static const radius = BorderRadius.all(Radius.circular(16));
  static const double spacing = 16.0;

  static BoxDecoration cardDecoration(BuildContext context) {
    return BoxDecoration(
      color: LumoColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: LumoColors.surfaceHighlight),
    );
  }
}
