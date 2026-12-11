import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_palette.dart';
import 'tokens.dart';

abstract final class AppTheme {
  static ThemeData light({bool arabic = false}) =>
      _build(Brightness.light, AppPalette.light, arabic);
  static ThemeData dark({bool arabic = false}) =>
      _build(Brightness.dark, AppPalette.dark, arabic);

  static ThemeData _build(Brightness b, AppPalette p, bool arabic) {
    final family = arabic ? 'Tajawal' : 'Jakarta';
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: b,
        ).copyWith(
          primary: AppColors.primary,
          surface: p.surface,
          onSurface: p.text,
          error: AppColors.red,
          outline: p.border,
        );
    final base = ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      fontFamily: family,
      fontFamilyFallback: [arabic ? 'Jakarta' : 'Tajawal'],
      scaffoldBackgroundColor: p.background,
      splashFactory: InkSparkle.splashFactory,
      extensions: [p],
    );
    final text = base.textTheme.apply(bodyColor: p.text, displayColor: p.text);
    return base.copyWith(
      textTheme: text.copyWith(
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.4),
        labelLarge: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlay(b),
      ),
      dividerTheme: DividerThemeData(color: p.border, space: 1, thickness: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.primarySoft,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: p.textSecondary,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: Rad.sheet),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.text,
        contentTextStyle: TextStyle(
          color: p.background,
          fontWeight: FontWeight.w600,
          fontFamily: family,
        ),
        shape: RoundedRectangleBorder(borderRadius: Rad.card),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : p.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : p.surfaceAlt,
        ),
        trackOutlineColor: WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }

  static SystemUiOverlayStyle overlay(Brightness b) => SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: b == Brightness.dark
        ? Brightness.light
        : Brightness.dark,
    systemNavigationBarColor: b == Brightness.dark
        ? AppPalette.dark.surface
        : Colors.white,
    systemNavigationBarIconBrightness: b == Brightness.dark
        ? Brightness.light
        : Brightness.dark,
  );
}
