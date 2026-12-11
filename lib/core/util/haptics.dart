import 'package:flutter/services.dart';

/// Haptic feedback gated by the user's setting (kept in sync by SettingsCubit).
abstract final class Haptics {
  static bool enabled = true;
  static void tap() {
    if (enabled) HapticFeedback.selectionClick();
  }

  static void confirm() {
    if (enabled) HapticFeedback.lightImpact();
  }
}
