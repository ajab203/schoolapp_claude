import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// خطوط SchoolApp — Earthy Elegance Typography
class AppFonts {
  AppFonts._();

  /// Tajawal — للعربية — حديث بلمسة هندسية
  static TextStyle tajawal({
    double size = 16,
    FontWeight weight = FontWeight.normal,
    Color? color,
    double? height,
  }) {
    return GoogleFonts.tajawal(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  /// Playfair Display — للعناوين الإنجليزية والأرقام — Serif فخم
  static TextStyle playfair({
    double size = 24,
    FontWeight weight = FontWeight.bold,
    Color? color,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  /// DM Sans — للنصوص العامة — وضوح مثالي للغتين
  static TextStyle dmSans({
    double size = 14,
    FontWeight weight = FontWeight.normal,
    Color? color,
  }) {
    return GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  // ===== Text Styles جاهزة للاستخدام =====

  static TextStyle get heading1 => tajawal(size: 28, weight: FontWeight.bold);
  static TextStyle get heading2 => tajawal(size: 22, weight: FontWeight.bold);
  static TextStyle get heading3 => tajawal(size: 18, weight: FontWeight.w600);
  static TextStyle get body => tajawal(size: 15);
  static TextStyle get bodySmall => tajawal(size: 13);
  static TextStyle get caption => tajawal(size: 12, weight: FontWeight.w300);
  static TextStyle get button => tajawal(size: 15, weight: FontWeight.w600);
  static TextStyle get label => tajawal(size: 11, weight: FontWeight.w500);
}
