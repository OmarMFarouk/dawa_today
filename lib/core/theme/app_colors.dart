import 'package:flutter/material.dart';

/// Brand constants. Surfaces and text come from [AppPalette] so dark mode works.
abstract final class AppColors {
  static const primary = Color(0xFF0077FF);
  static const primaryDark = Color(0xFF0059C6);
  static const indigo = Color(0xFF4F46E5);
  static const mint = Color(0xFF89E1BC);
  static const amber = Color(0xFFF59E0B);
  static const red = Color(0xFFEF4444);
  static const green = Color(0xFF10B981);

  static const brandGradient = [primaryDark, indigo];
  static const primaryGradient = [primary, primaryDark];
}
