import 'package:flutter/material.dart';

/// لوحة الألوان المستخلصة من التقرير (صفحة 7) بهوية خاصة لتطبيق «سكينة».
class AppColors {
  AppColors._();

  // Dark Green Theme (الوضع الداكن الهادئ الافتراضي)
  static const Color primaryGreen = Color(0xFF53A88B);
  static const Color darkBackground = Color(0xFF003231);
  static const Color darkSurface = Color(0xFF0B2F2E);
  static const Color darkCard = Color(0xFF193737);
  static const Color darkCardBorder = Color(0xFF28504E);
  static const Color mintAccent = Color(0xFFAAFFE3);
  static const Color actionGreen = Color(0xFF12A45F);
  static const Color darkTextPrimary = Color(0xFFF3FBF8);
  static const Color darkTextSecondary = Color(0xFFBDD8CE);

  // Paper Theme (ورق المصحف)
  static const Color paperBackground = Color(0xFFFEF6DF);
  static const Color paperCard = Color(0xFFF6EBD0);
  static const Color paperBorder = Color(0xFFE0D1A9);
  static const Color paperTextPrimary = Color(0xFF1C2926);
  static const Color paperTextSecondary = Color(0xFF55665F);
  static const Color paperPrimary = Color(0xFF1A7A54);

  // Modern Light Theme (الوضع الفاتح العصري)
  static const Color lightBackground = Color(0xFFF3F7F5);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFD6E5DF);
  static const Color lightTextPrimary = Color(0xFF0D2827);
  static const Color lightTextSecondary = Color(0xFF4B6B68);
  static const Color lightPrimary = Color(0xFF12805C);

  // Tajweed color guide
  static const Color tajweedGhunnah = Color(0xFF1FA65A);
  static const Color tajweedIkhfa = Color(0xFFD97706);
  static const Color tajweedQalqalah = Color(0xFF2563EB);
  static const Color tajweedMadd = Color(0xFFDC2626);
  static const Color tajweedIdgham = Color(0xFF7C3AED);

  // Status colors
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color gold = Color(0xFFE8B955);
}
