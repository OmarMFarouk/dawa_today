import 'package:flutter/material.dart';

class AppColors {
  // Light background — soft blue-tinted white
  static const backGround = Color(0xFFF4F8FA);

  // Primary logo blue used throughout the UI
  static const primary = Color(0xFF0077FF);
  static const primaryLight = Color(0xFF3392FF);
  static const primaryDark = Color(0xFF0059C6);

  static const primaryGradient = [Color(0xFF0077FF), Color(0xFF0059C6)];

  // Secondary — dark text / surfaces
  static const secondary = Color(0xFF1A1A2E);
  static const secondaryGradient = [Color(0xFF1A1A2E), Color(0xFF16213E)];

  // Soft gradients for cards & overlays
  static final tertiaryGradient = [
    primary.withOpacity(0.12),
    primary.withOpacity(0.05),
  ];
  static final quaternaryGradient = [
    primary.withOpacity(0.08),
    primary.withOpacity(0.03),
  ];

  // Hero banner — deep blue to tech-purple promo card on Home
  static const promoBannerGradient = [Color(0xFF0059C6), Color(0xFF4F46E5)];

  // Shortage/availability colours
  static const shortage = Color(0xFFF59E0B);
  static const available = Color(
    0xFF0077FF,
  ); // Swapped to primary blue for consistency
  static const scarce = Color(0xFFEF4444);

  // Text
  static const primaryFont = Colors.white;
  static const textPrimary = Color(0xFF1A1A2E);
  static const textSecondary = Color(0xFF6B7280);
  static const textMuted = Color(0xFF9CA3AF);

  // UI
  static const cardBg = Colors.white;
  static const divider = Color(0xFFE5E7EB);
  static const chipBg = Color(0xFFF3F4F6);

  // Standard
  static const grey = Color(0xFF9CA3AF);
  static const red = Color(0xFFEF4444);
  static const green = Color(0xFF10B981);
  static const mintGreen = Color(0xFF89E1BC);
  static const blue = Color(0xFF0077FF);
  static const orange = Color(0xFFF59E0B);
  static const purple = Color(0xFF8B5CF6);
}

// import 'package:flutter/material.dart';

// class AppColors {
//   // Light background — soft green-tinted white
//   static const backGround = Color(0xFFF5F9F7);

//   // Primary green used throughout the UI
//   static const primary = Color(0xFF1B8A5A);
//   static const primaryLight = Color(0xFF27AE72);
//   static const primaryDark = Color(0xFF146645);

//   static const primaryGradient = [Color(0xFF1B8A5A), Color(0xFF146645)];

//   // Secondary — dark text / surfaces
//   static const secondary = Color(0xFF1A1A2E);
//   static const secondaryGradient = [Color(0xFF1A1A2E), Color(0xFF16213E)];

//   // Soft gradients for cards & overlays
//   static final tertiaryGradient = [
//     primary.withOpacity(0.12),
//     primary.withOpacity(0.05),
//   ];
//   static final quaternaryGradient = [
//     primary.withOpacity(0.08),
//     primary.withOpacity(0.03),
//   ];

//   // Hero banner — the blue-purple promo card on Home
//   static const promoBannerGradient = [Color(0xFF3A5BDB), Color(0xFF6B3FD4)];

//   // Shortage/availability colours
//   static const shortage = Color(0xFFF59E0B);
//   static const available = Color(0xFF1B8A5A);
//   static const scarce = Color(0xFFEF4444);

//   // Text
//   static const primaryFont = Colors.white;
//   static const textPrimary = Color(0xFF1A1A2E);
//   static const textSecondary = Color(0xFF6B7280);
//   static const textMuted = Color(0xFF9CA3AF);

//   // UI
//   static const cardBg = Colors.white;
//   static const divider = Color(0xFFE5E7EB);
//   static const chipBg = Color(0xFFF3F4F6);

//   // Standard
//   static const grey = Color(0xFF9CA3AF);
//   static const red = Color(0xFFEF4444);
//   static const green = Color(0xFF10B981);
//   static const mintGreen = Color(0xFF89E1BC);
//   static const blue = Color(0xFF3B82F6);
//   static const orange = Color(0xFFF59E0B);
//   static const purple = Color(0xFF8B5CF6);
// }
