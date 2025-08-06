import 'package:flutter/material.dart';

/// A class to hold all the dimensional constants for consistent spacing and sizing.
class AppDimensions {
  // Private constructor to prevent instantiation
  AppDimensions._();

  // --- Padding and Margins ---
  static const double p4 = 4.0;
  static const double p8 = 8.0;
  static const double p12 = 12.0;
  static const double p16 = 16.0;
  static const double p20 = 20.0;
  static const double p24 = 24.0;
  static const double p32 = 32.0;
  static const double p48 = 48.0;
  static const double p64 = 64.0;

  // --- Object Spacing ---
  static const Widget horizontalSpaceSmall = SizedBox(width: p8);
  static const Widget horizontalSpaceMedium = SizedBox(width: p16);
  static const Widget horizontalSpaceLarge = SizedBox(width: p24);
  static const Widget horizontalSpaceXLarge = SizedBox(width: p48);

  static const Widget verticalSpaceSmall = SizedBox(height: p8);
  static const Widget verticalSpaceMedium = SizedBox(height: p16);
  static const Widget verticalSpaceLarge = SizedBox(height: p24);
  static const Widget verticalSpaceMassive = SizedBox(height: p64);

  // --- Border Radius ---
  static const double r4 = 4.0;
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r16 = 16.0;
  static const double r24 = 24.0;
  static const double rFull = 1000.0; // For circular elements

  // --- Icon Sizes ---
  static const double iconSizeSmall = 18.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 28.0;
  static const double iconSizeXLarge = 38.0;
  static const double iconSizeXXLarge = 42.0;
}
