import 'package:flutter/material.dart';

// Colours copied from the website (frontend/public/css/base.css).
class AppColors {
  static const Color green900 = Color(0xFF10231A);
  static const Color green700 = Color(0xFF2F6B1F);
  static const Color green600 = Color(0xFF3A7F26);
  static const Color green100 = Color(0xFFE6F6C4);
  static const Color green50 = Color(0xFFF4FBE3);
  static const Color lime = Color(0xFFC9F36B);
  static const Color limeDark = Color(0xFF7CC52B);
  static const Color accent = Color(0xFFE8823A);
  static const Color accent600 = Color(0xFFC8611A);
  static const Color accent100 = Color(0xFFFCEBDC);
  static const Color red = Color(0xFFB3261E);
  static const Color red100 = Color(0xFFFDE7E5);
  static const Color blue = Color(0xFF1D5FA8);
  static const Color blue100 = Color(0xFFE3EEFB);
  static const Color yellow100 = Color(0xFFFFF4D6);
  static const Color yellow700 = Color(0xFF8A5A00);
  static const Color muted = Color(0xFF4F5F55);
  static const Color border = Color(0xFFE2DFD1);
  static const Color background = Color(0xFFF6F3E8);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green700,
      primary: AppColors.green700,
      secondary: AppColors.accent,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.green900,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.green700, width: 2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.green700,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.green700,
        minimumSize: const Size(64, 46),
        side: const BorderSide(color: AppColors.green700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: AppColors.green700,
      unselectedItemColor: AppColors.muted,
      type: BottomNavigationBarType.fixed,
      selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
      unselectedLabelStyle: TextStyle(fontSize: 12),
    ),
  );
}
