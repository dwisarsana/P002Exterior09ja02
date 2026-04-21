import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color slateGray = Color(0xFF708090);
  static const Color sageGreen = Color(0xFF9DC183);
  static const Color terracotta = Color(0xFFE2725B);
  
  static const Color softWhiteBackground = Color(0xFFF5F5F5);
  static const Color deepNightBackground = Color(0xFF1E1E24);
  static const Color nightSurface = Color(0xFF2B2B36);

  static const Color textDark = Color(0xFF1E1E24);
  static const Color textLight = Color(0xFFF5F5F5);

  // Text Styles
  static TextTheme _textTheme(bool isDark) {
    Color textColor = isDark ? textLight : textDark;
    return TextTheme(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textColor,
        letterSpacing: 0.5,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textColor,
        letterSpacing: 0.5,
      ),
      bodyLarge: GoogleFonts.lato(
        fontSize: 18,
        color: textColor,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.lato(
        fontSize: 16,
        color: textColor,
        height: 1.5,
      ),
      labelLarge: GoogleFonts.lato(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: textColor,
        letterSpacing: 1.0,
      ),
    );
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: softWhiteBackground,
    primaryColor: slateGray,
    colorScheme: const ColorScheme.light(
      primary: slateGray,
      secondary: sageGreen,
      tertiary: terracotta,
      surface: softWhiteBackground,
      onPrimary: Colors.white,
      onSecondary: textDark,
      onSurface: textDark,
    ),
    textTheme: _textTheme(false),
    iconTheme: const IconThemeData(color: slateGray),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: deepNightBackground,
    primaryColor: slateGray,
    colorScheme: const ColorScheme.dark(
      primary: slateGray,
      secondary: nightSurface,
      tertiary: terracotta,
      surface: nightSurface,
      onPrimary: Colors.white,
      onSecondary: textLight,
      onSurface: textLight,
    ),
    textTheme: _textTheme(true),
    iconTheme: const IconThemeData(color: sageGreen),
  );
}
