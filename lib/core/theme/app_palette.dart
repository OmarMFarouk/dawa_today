import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Semantic colours that change with brightness. Read via `context.pal`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.textSecondary,
    required this.textMuted,
    required this.primarySoft,
    required this.successSoft,
    required this.warningSoft,
    required this.dangerSoft,
    required this.skeleton,
    required this.skeletonHighlight,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color textSecondary;
  final Color textMuted;
  final Color primarySoft;
  final Color successSoft;
  final Color warningSoft;
  final Color dangerSoft;
  final Color skeleton;
  final Color skeletonHighlight;

  static const light = AppPalette(
    background: Color(0xFFF4F8FA),
    surface: Colors.white,
    surfaceAlt: Color(0xFFEEF3F7),
    border: Color(0xFFE3E9EF),
    text: Color(0xFF1A1A2E),
    textSecondary: Color(0xFF5B6475),
    textMuted: Color(0xFF8A93A3),
    primarySoft: Color(0xFFE6F1FF),
    successSoft: Color(0xFFE3F7EF),
    warningSoft: Color(0xFFFEF1D6),
    dangerSoft: Color(0xFFFDE7E7),
    skeleton: Color(0xFFE6ECF1),
    skeletonHighlight: Color(0xFFF6F9FB),
  );

  static const dark = AppPalette(
    background: Color(0xFF0D1220),
    surface: Color(0xFF161D2F),
    surfaceAlt: Color(0xFF1E2740),
    border: Color(0xFF263150),
    text: Color(0xFFF1F4FA),
    textSecondary: Color(0xFFA9B3C7),
    textMuted: Color(0xFF7783A0),
    primarySoft: Color(0xFF12274A),
    successSoft: Color(0xFF0F2E27),
    warningSoft: Color(0xFF3A2E10),
    dangerSoft: Color(0xFF3B1A1E),
    skeleton: Color(0xFF1E2740),
    skeletonHighlight: Color(0xFF2A3556),
  );

  Color get primary => AppColors.primary;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceAlt: l(surfaceAlt, other.surfaceAlt),
      border: l(border, other.border),
      text: l(text, other.text),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      primarySoft: l(primarySoft, other.primarySoft),
      successSoft: l(successSoft, other.successSoft),
      warningSoft: l(warningSoft, other.warningSoft),
      dangerSoft: l(dangerSoft, other.dangerSoft),
      skeleton: l(skeleton, other.skeleton),
      skeletonHighlight: l(skeletonHighlight, other.skeletonHighlight),
    );
  }
}

extension PaletteX on BuildContext {
  AppPalette get pal => Theme.of(this).extension<AppPalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
