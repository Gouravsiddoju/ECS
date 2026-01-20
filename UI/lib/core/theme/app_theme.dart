import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_config.dart';

class AppTheme {
  // Royal Group Colors
  static const Color royalBlue = Color(0xFF0056B3);
  static const Color royalDark = Color(0xFF003D80);
  static const Color royalBg = Color(0xFFF5F7FA);

  // Sea Palace Colors
  static const Color seaGold = Color(0xFFD4AF37);
  static const Color seaDark = Color(0xFF8B7322);

  // Common Colors
  static const Color white = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF757575);
  static const Color success = Color(0xFF28A745); // Approved
  static const Color error = Color(0xFFDC3545);   // Rejected/Deduction
  static const Color warning = Color(0xFFFFC107); // Pending

  static ThemeData getTheme(AppFlavor flavor) {
    switch (flavor) {
      case AppFlavor.royalGroup:
        return royalGroupTheme;
      case AppFlavor.seaPalace:
        return seaPalaceTheme;
    }
  }

  static ThemeData royalGroupTheme = _buildTheme(
    primary: royalBlue,
    secondary: royalDark,
    background: royalBg,
  );

  static ThemeData seaPalaceTheme = _buildTheme(
    primary: seaGold,
    secondary: seaDark,
    background: Colors.white,
  );

  static ThemeData _buildTheme({
    required Color primary,
    required Color secondary,
    required Color background,
  }) {
    return ThemeData(
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: secondary,
        surface: white,
        error: error,
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primary),
        titleTextStyle: GoogleFonts.inter(
          color: primary,
          fontSize: 18, 
          fontWeight: FontWeight.w600
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        labelStyle: const TextStyle(color: textSecondary),
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.only(bottom: 12),
      ),
    );
  }
}
