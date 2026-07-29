import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1E40AF), // Premium Royal Blue
        primary: const Color(0xFF1E40AF),    // Royal Blue
        primaryContainer: const Color(0xFFDBEAFE), // Ice Blue Container
        secondary: const Color(0xFFD97706),  // Amber Gold accents
        background: Colors.white,            // Pure White background
        surface: const Color(0xFFF1F5F9),    // Cool Slate surface
      ),
      scaffoldBackgroundColor: Colors.white,
      textTheme: GoogleFonts.cairoTextTheme(),
      useMaterial3: true,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E40AF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDBEAFE),
        labelTextStyle: MaterialStateProperty.all(
          GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0xFF1E40AF).withOpacity(0.08),
      ),
    );
  }
}
