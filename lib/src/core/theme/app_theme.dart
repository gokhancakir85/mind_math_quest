
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // --- Color Palette ---
  static const Color primaryColor = Color(0xFF2C3E50); // Deep Slate Blue
  static const Color secondaryColor = Color(0xFF34495E); // Darker Slate
  static const Color accentColor = Color(0xFFF1C40F); // Sunflower Yellow
  static const Color correctColor = Color(0xFF2ECC71); // Emerald Green
  static const Color incorrectColor = Color(0xFFE74C3C); // Alizarin Red
  static const Color lightBackgroundColor = Color(0xFFECF0F1); // Light Grey
  static const Color textColor = Colors.white;

  // --- Main Theme Data ---
  static final ThemeData themeData = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    
    // --- Colors ---
    primaryColor: primaryColor,
    scaffoldBackgroundColor: primaryColor,
    colorScheme: const ColorScheme.dark(
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: accentColor,
      surface: secondaryColor,
      onPrimary: textColor,
      onSecondary: textColor,
      onSurface: textColor,
      error: incorrectColor,
      brightness: Brightness.dark,
    ),

    // --- Typography ---
    textTheme: GoogleFonts.poppinsTextTheme(
      ThemeData.dark().textTheme.apply(
        bodyColor: textColor,
        displayColor: textColor,
      ),
    ),

    // --- Component Styles ---
    appBarTheme: const AppBarTheme(
      backgroundColor: secondaryColor,
      elevation: 4,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    ),

    cardTheme: CardThemeData(
      color: secondaryColor,
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accentColor,
        foregroundColor: primaryColor,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        textStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: secondaryColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      hintStyle: TextStyle(color: textColor.withAlpha((255 * 0.6).round())),
    ),
  );
}
