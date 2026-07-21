import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color background    = Color(0xFFFDFCF8);
  static const Color surface       = Color(0xFFF5F0E8);
  static const Color textPrimary   = Color(0xFF2D1F16);
  static const Color textSecondary = Color(0xFF6B5B50);

  // Admin — Mocha & Gold
  static const Color adminPrimary   = Color(0xFF6F4E37);
  static const Color adminSecondary = Color(0xFFD4AF37);
  static const Color adminLight     = Color(0xFFF0E6D3);
  static const Color adminDark      = Color(0xFF2A1810);

  // Teacher — Olive & Sage
  static const Color teacherPrimary   = Color(0xFF556B2F);
  static const Color teacherSecondary = Color(0xFF8FBC8F);
  static const Color teacherLight     = Color(0xFFE8EDE0);
  static const Color teacherDark      = Color(0xFF2D3A19);

  // Parent — Terracotta & Cream
  static const Color parentPrimary   = Color(0xFFE2725B);
  static const Color parentSecondary = Color(0xFFF5F5DC);
  static const Color parentLight     = Color(0xFFF8E8E4);
  static const Color parentDark      = Color(0xFF8B3020);
  static const Color parentAccent    = Color(0xFFCC4E5C);

  // Student — Sky & Mint
  static const Color studentPrimary   = Color(0xFF4A90D9);
  static const Color studentSecondary = Color(0xFF52B788);
  static const Color studentLight     = Color(0xFFE8F4FF);
  static const Color studentDark      = Color(0xFF1A4F8A);

  // Semantic
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error   = Color(0xFFE53935);
  static const Color info    = Color(0xFF2196F3);

  // Glassmorphism — استخدام withValues بدلاً من withOpacity
  static Color get glassWhite  => Colors.white.withValues(alpha: 0.20);
  static Color get glassBorder => Colors.white.withValues(alpha: 0.30);

  // Dark Mode
  static const Color adminDarkBg   = Color(0xFF2A1810);
  static const Color teacherDarkBg = Color(0xFF1A2010);
  static const Color parentDarkBg  = Color(0xFF2A1510);

  // Gradients
  static const LinearGradient adminGradient = LinearGradient(
    colors: [Color(0xFF6F4E37), Color(0xFF6B4F3A)],
    begin: Alignment.topLeft, end: Alignment.bottomRight);

  static const LinearGradient teacherGradient = LinearGradient(
    colors: [Color(0xFF556B2F), Color(0xFF7A9B45)],
    begin: Alignment.topLeft, end: Alignment.bottomRight);

  static const LinearGradient parentGradient = LinearGradient(
    colors: [Color(0xFFE2725B), Color(0xFFCC4E5C)],
    begin: Alignment.topLeft, end: Alignment.bottomRight);
}
