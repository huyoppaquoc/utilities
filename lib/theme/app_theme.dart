import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ink = Color(0xFF202A35);
  static const muted = Color(0xFF76818D);
  static const line = Color(0xFFE7EBEF);
  static const canvas = Color(0xFFF6F8F9);
  static const green = Color(0xFF277A63);
  static const greenPale = Color(0xFFEAF4F0);
  static const error = Color(0xFFB54747);
  static const inputHint = Color(0xFFA3ACB4);
  static const outputSurface = Color(0xFFF8FAF9);
}

abstract final class AppTheme {
  static final light = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green,
      primary: AppColors.green,
      surface: Colors.white,
      error: AppColors.error,
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        color: AppColors.ink,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.3,
      ),
      titleLarge: TextStyle(
        color: AppColors.ink,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      bodyMedium: TextStyle(color: AppColors.ink, fontSize: 14, height: 1.5),
      bodySmall: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.green, width: 1.5),
      ),
      hintStyle: const TextStyle(color: AppColors.inputHint, fontSize: 13),
    ),
  );
}
