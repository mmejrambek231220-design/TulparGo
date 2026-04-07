import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'palette.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Palette.darkBg,
      primaryColor: Palette.primary,
      colorScheme: const ColorScheme.dark(
        primary: Palette.primary,
        secondary: Palette.accent,
        surface: Palette.darkCard,
        error: Palette.error,
      ),
      textTheme: GoogleFonts.quicksandTextTheme(
        _buildTextTheme(Palette.textPrimaryDark),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Palette.darkBg,
        elevation: 0,
        titleTextStyle: GoogleFonts.quicksand(
          color: Palette.textPrimaryDark,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: Palette.textPrimaryDark),
      ),
      cardTheme: CardThemeData(
        color: Palette.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Palette.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Palette.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Palette.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Palette.primary, width: 2),
        ),
        hintStyle: const TextStyle(color: Palette.textHint),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Palette.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.quicksand(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Palette.darkCard,
        selectedItemColor: Palette.primary,
        unselectedItemColor: Palette.grey2,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: Palette.lightBg,
      primaryColor: Palette.primary,
      colorScheme: const ColorScheme.light(
        primary: Palette.primary,
        secondary: Palette.accent,
        surface: Palette.lightCard,
        error: Palette.error,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        _buildTextTheme(Palette.textPrimaryLight),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Palette.lightBg,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          color: Palette.textPrimaryLight,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: Palette.textPrimaryLight),
      ),
      cardTheme: CardThemeData(
        color: Palette.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Palette.lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Palette.primary, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Palette.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(Color color) {
    return TextTheme(
      displayLarge: TextStyle(color: color, fontWeight: FontWeight.w700),
      displayMedium: TextStyle(color: color, fontWeight: FontWeight.w700),
      displaySmall: TextStyle(color: color, fontWeight: FontWeight.w700),
      headlineLarge: TextStyle(color: color, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(color: color, fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(color: color, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(color: color, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(color: color, fontWeight: FontWeight.w500),
      titleSmall: TextStyle(color: color, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(color: color),
      bodyMedium: TextStyle(color: color),
      bodySmall: TextStyle(color: Palette.textSecondary),
      labelLarge: TextStyle(color: color, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(color: Palette.textSecondary),
      labelSmall: TextStyle(color: Palette.textSecondary),
    );
  }
}
