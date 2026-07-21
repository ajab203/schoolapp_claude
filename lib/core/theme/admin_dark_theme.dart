import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_fonts.dart';

class AdminDarkTheme {
  AdminDarkTheme._();

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.adminDarkBg,
      fontFamily: 'Tajawal',
      colorScheme: ColorScheme.dark(
        primary: AppColors.adminSecondary,
        secondary: AppColors.adminSecondary,
        surface: const Color(0xFF3A2818),
        onPrimary: AppColors.adminDarkBg,
        onSecondary: AppColors.adminDarkBg,
        onSurface: const Color(0xFFF0E6D3),
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF3A2818),
        elevation: 4.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFF2A1810),
        foregroundColor: const Color(0xFFF0E6D3),
        titleTextStyle: AppFonts.tajawal(size: 18, weight: FontWeight.bold, color: const Color(0xFFF0E6D3)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF2A1810),
        selectedItemColor: Color(0xFFD4AF37),
        unselectedItemColor: Color(0xFF6B5B50),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Color(0xFF2A1810),
      ),
      iconTheme: const IconThemeData(color: Color(0xFFF0E6D3)),
      textTheme: TextTheme(
        headlineLarge: AppFonts.tajawal(size: 28, weight: FontWeight.bold, color: const Color(0xFFF0E6D3)),
        headlineMedium: AppFonts.tajawal(size: 22, weight: FontWeight.bold, color: const Color(0xFFF0E6D3)),
        titleLarge: AppFonts.tajawal(size: 18, weight: FontWeight.w600, color: const Color(0xFFF0E6D3)),
        bodyLarge: AppFonts.tajawal(size: 15, color: const Color(0xFFF0E6D3)),
        bodyMedium: AppFonts.tajawal(size: 13, color: const Color(0xFFF0E6D3)),
        labelSmall: AppFonts.tajawal(size: 12, weight: FontWeight.w300, color: const Color(0xFFF0E6D3)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.adminSecondary,
          foregroundColor: AppColors.adminDarkBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF3A2818),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        labelStyle: const TextStyle(color: Color(0xFF6B5B50)),
        hintStyle: const TextStyle(color: Color(0xFF6B5B50)),
      ),
      dividerTheme: const DividerThemeData(color: Color(0xFF3A2818)),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFF3A2818),
        labelStyle: const TextStyle(color: Color(0xFFF0E6D3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
