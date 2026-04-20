import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color caramelBrown = Color(0xFFA67B5B);
  static const Color latteBeige = Color(0xFFE3D5CA);
  static const Color sunsetOrange = Color(0xFFEE964B);
  
  static const Color creamBackground = Color(0xFFFAF3E0);
  static const Color espressoBackground = Color(0xFF2C241E);
  static const Color espressoSurface = Color(0xFF3E3228);

  static const Color textDark = Color(0xFF3E3228);
  static const Color textLight = Color(0xFFE3D5CA);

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
    scaffoldBackgroundColor: creamBackground,
    primaryColor: caramelBrown,
    colorScheme: const ColorScheme.light(
      primary: caramelBrown,
      secondary: latteBeige,
      tertiary: sunsetOrange,
      surface: latteBeige,
      onPrimary: Colors.white,
      onSecondary: textDark,
      onSurface: textDark,
    ),
    textTheme: _textTheme(false),
    iconTheme: const IconThemeData(color: caramelBrown),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: espressoBackground,
    primaryColor: caramelBrown,
    colorScheme: const ColorScheme.dark(
      primary: caramelBrown,
      secondary: espressoSurface,
      tertiary: sunsetOrange,
      surface: espressoSurface,
      onPrimary: Colors.white,
      onSecondary: textLight,
      onSurface: textLight,
    ),
    textTheme: _textTheme(true),
    iconTheme: const IconThemeData(color: latteBeige),
  );
}
