import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const ember = Color(0xFFE86A4A);
  static const peacock = Color(0xFF4FA3C7);
  static const brass = Color(0xFFE5A93C);

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final canvas = dark ? const Color(0xFF0A0B0D) : const Color(0xFFFAF6F0);
    final surface = dark ? const Color(0xFF13151A) : Colors.white;
    final nested = dark ? const Color(0xFF1B1E25) : const Color(0xFFF3ECE2);
    final border = dark ? const Color(0xFF262A33) : const Color(0xFFE6DDD0);
    final accent = dark ? ember : const Color(0xFFC84B31);
    final secondary = dark ? peacock : const Color(0xFF1D5B79);
    final foreground = dark ? const Color(0xFFF5F2EB) : const Color(0xFF1A1816);
    final muted = dark ? const Color(0xFF9B978E) : const Color(0xFF686056);
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: canvas,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accent,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: Colors.white,
        error: dark ? const Color(0xFFE5534B) : const Color(0xFFC93B3B),
        onError: Colors.white,
        surface: surface,
        onSurface: foreground,
      ),
      dividerColor: border,
      textTheme: GoogleFonts.plusJakartaSansTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ).apply(bodyColor: foreground, displayColor: foreground),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: border),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: nested,
        hintStyle: TextStyle(color: muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displaySmall: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          height: 1.15,
          color: foreground,
        ),
        headlineSmall: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          height: 1.25,
          color: foreground,
        ),
      ),
    );
  }
}
