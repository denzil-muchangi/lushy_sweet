import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminTheme {
  static const Color background = Color(0xFFF5F7FB);
  static const Color sidebarBackground = Color(0xFFFFFFFF);
  static const Color primaryBlue = Color(0xFF2F80ED);
  static const Color successGreen = Color(0xFF27AE60);
  static const Color warningYellow = Color(0xFFF2C94C);
  static const Color errorRed = Color(0xFFEB5757);
  static const Color textMain = Color(0xFF333333);
  static const Color textSecondary = Color(0xFF828282);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
      primary: primaryBlue,
      surface: sidebarBackground,
      onSurface: textMain,
    ),
    textTheme: GoogleFonts.interTextTheme().copyWith(
      headlineSmall: GoogleFonts.inter(fontWeight: FontWeight.bold, color: textMain),
      titleLarge: GoogleFonts.inter(fontWeight: FontWeight.bold, color: textMain),
      bodyMedium: GoogleFonts.inter(color: textMain),
      bodySmall: GoogleFonts.inter(color: textSecondary),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
      ),
    ),
  );

  static const List<Color> cardGradients = [
    Color(0xFFFF8B9C), Color(0xFFFF4B6F), // Pink/Red
    Color(0xFF4AC7ED), Color(0xFF2F80ED), // Blue
    Color(0xFF81E5B4), Color(0xFF27AE60), // Green
    Color(0xFFBB86FC), Color(0xFF9B51E0), // Purple
  ];
}
