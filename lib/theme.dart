import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0F1115), // Deep dark background like Gym apps
    primaryColor: const Color(0xFF00C8FF), // Neon Blue
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF00C8FF),
      secondary: Color(0xFFFF4C00), // Neon Orange
      surface: Color(0xFF1A1D24),
      onSurface: Colors.white,
    ),
    textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
      bodyLarge: const TextStyle(fontSize: 16, color: Colors.white70),
    ),
    useMaterial3: true,
  );
}
