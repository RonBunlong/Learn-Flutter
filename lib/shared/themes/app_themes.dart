import 'package:flutter/material.dart';
import 'package:vibebuy/core/constants/colors.dart';
import 'package:vibebuy/core/constants/dimensions.dart';

/// Centralized theme configuration for the VibeBuy app, based on the new design.
class AppTheme {
  AppTheme._();

  /// The light theme configuration.
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    fontFamily: 'Inter', // Example font, replace if you have a custom one
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.primary,
      error: AppColors.error,
      background: AppColors.backgroundLight,
      surface: AppColors.surfaceLight,
      surfaceVariant: Color(0xFFE8E8E8), // For stepper/quantity background
      onPrimary: AppColors.white,
      onSecondary: AppColors.white,
      onBackground: AppColors.textPrimaryDark,
      onSurface: AppColors.textPrimaryDark,
      onSurfaceVariant: AppColors.textPrimaryDark,
      onError: AppColors.white,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: AppColors.surfaceLight,
      foregroundColor: AppColors.textPrimaryDark,
      centerTitle: true,
    ),
    textTheme: _textTheme(AppColors.textPrimaryDark),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r24),
        ),
        padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.p12, horizontal: AppDimensions.p24),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceLight,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const CircleBorder(),
      checkColor: MaterialStateProperty.all(AppColors.white),
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return AppColors.primary;
        }
        return Colors.grey.shade300;
      }),
    ),
  );

  /// The dark theme configuration.
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    fontFamily: 'Inter', // Example font
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.primary,
      error: AppColors.error,
      background: AppColors.backgroundDark,
      surface: AppColors.surfaceDark,
      surfaceVariant: Color(0xFF3D3E42), // For stepper background
      onPrimary: AppColors.white,
      onSecondary: AppColors.white,
      onBackground: AppColors.textPrimaryLight,
      onSurface: AppColors.textPrimaryLight,
      onSurfaceVariant: AppColors.textPrimaryLight,
      onError: AppColors.white,
    ),
    appBarTheme: const AppBarTheme(
      elevation: 0,
      backgroundColor: AppColors.surfaceDark,
      foregroundColor: AppColors.textPrimaryLight,
      centerTitle: true,
    ),
    textTheme: _textTheme(AppColors.textPrimaryLight),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.r24),
        ),
        padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.p12, horizontal: AppDimensions.p24),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceDark,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textSecondary,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const CircleBorder(),
      checkColor: MaterialStateProperty.all(AppColors.white),
      fillColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return AppColors.primary;
        }
        return Colors.grey.shade600;
      }),
    ),
  );

  static TextTheme _textTheme(Color textColor) {
    return TextTheme(
      displayLarge: TextStyle(
          fontSize: 28, fontWeight: FontWeight.bold, color: textColor),
      displayMedium: TextStyle(
          fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
      headlineMedium: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w600, color: textColor),
      titleLarge: TextStyle(
          fontSize: 18, fontWeight: FontWeight.w600, color: textColor),
      titleMedium: TextStyle(
          fontSize: 16, fontWeight: FontWeight.w500, color: textColor),
      bodyLarge: TextStyle(
          fontSize: 16, fontWeight: FontWeight.normal, color: textColor),
      bodyMedium: TextStyle(
          fontSize: 14, fontWeight: FontWeight.normal, color: textColor),
      labelLarge: TextStyle(
          fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
    );
  }
}
