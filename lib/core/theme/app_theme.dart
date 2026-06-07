// lib/core/theme/app_theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary Palette — Deep Indigo + Coral Accent
  static const primary = Color(0xFF4F46E5);       // Indigo-600
  static const primaryLight = Color(0xFF818CF8);  // Indigo-400
  static const primaryDark = Color(0xFF3730A3);   // Indigo-800
  static const accent = Color(0xFFFF6B6B);        // Coral
  static const accentGold = Color(0xFFFFBE0B);    // Gold
  static const accentGreen = Color(0xFF06D6A0);   // Mint
  static const accentPurple = Color(0xFF9B5DE5);  // Purple

  // Backgrounds
  static const background = Color(0xFF0F0E17);     // Near-black
  static const surface = Color(0xFF1A1928);        // Dark card
  static const surfaceLight = Color(0xFF252438);   // Lighter card
  static const surfaceAccent = Color(0xFF2D2B45);  // Accent card

  // Text
  static const textPrimary = Color(0xFFF8F8FF);
  static const textSecondary = Color(0xFFADA9CC);
  static const textMuted = Color(0xFF6B6888);

  // Status
  static const success = Color(0xFF06D6A0);
  static const error = Color(0xFFEF476F);
  static const warning = Color(0xFFFFBE0B);
  static const info = Color(0xFF118AB2);

  // Language category colors
  static const vocabColor = Color(0xFF4F46E5);
  static const grammarColor = Color(0xFF9B5DE5);
  static const phraseColor = Color(0xFFFF6B6B);
  static const pronunciationColor = Color(0xFF06D6A0);
  static const conversationColor = Color(0xFFFFBE0B);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.nunito(
          fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimary,
        ),
        displayMedium: GoogleFonts.nunito(
          fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
        ),
        headlineLarge: GoogleFonts.nunito(
          fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
        ),
        headlineMedium: GoogleFonts.nunito(
          fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
        ),
        titleLarge: GoogleFonts.nunito(
          fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
        ),
        titleMedium: GoogleFonts.nunito(
          fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary,
        ),
        labelLarge: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}