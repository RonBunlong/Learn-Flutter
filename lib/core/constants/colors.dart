import 'package:flutter/material.dart';

/// A class to hold all the color constants for the VibeBuy app, based on the new design.
class AppColors {
  // Private constructor to prevent instantiation
  AppColors._();

  // --- Primary Palette (from the buttons and highlights) ---
  static const Color primary = Color(0xFFF26B4B);

  // --- Neutral & Text Colors ---
  static const Color textPrimaryDark = Color(0xFF1F2022);
  static const Color textPrimaryLight = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF6E7179);
  
  // --- Background Colors ---
  static const Color backgroundLight = Color(0xFFF5F5F5);
  static const Color backgroundDark = Color(0xFF1F2022);

  // --- Surface/Card Colors ---
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF2C2D30);

  // --- General ---
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Colors.grey;
  static const Color lightGrey = Color(0xFFE0E0E0);
  static const Color error = Colors.red;
  static const Color success = Colors.green;
}
