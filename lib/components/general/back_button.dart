import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../src/app_colors.dart';

/// A reusable back button that fits the Dawa Now design language.
///
/// Usage variants:
///   AppBackButton()                        // default: icon only, light bg
///   AppBackButton(label: 'Scan Another')   // with label
///   AppBackButton.onGradient()             // white version for gradient headers
class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    this.label,
    this.onTap,
    this.style = AppBackButtonStyle.light,
  });

  /// Optional text next to the arrow.
  final String? label;

  /// Override the back action. Defaults to Navigator.pop.
  final VoidCallback? onTap;

  /// Visual style — use [AppBackButtonStyle.onGradient] when sitting on a
  /// colored/gradient background.
  final AppBackButtonStyle style;

  /// Convenience constructor for gradient/dark backgrounds.
  const AppBackButton.onGradient({super.key, this.label, this.onTap})
    : style = AppBackButtonStyle.onGradient;

  @override
  Widget build(BuildContext context) {
    final isOnGradient = style == AppBackButtonStyle.onGradient;

    final iconColor = isOnGradient ? Colors.white : AppColors.textPrimary;
    final bgColor = isOnGradient
        ? Colors.white.withOpacity(0.18)
        : AppColors.chipBg;
    final borderColor = isOnGradient
        ? Colors.white.withOpacity(0.28)
        : AppColors.divider;
    final labelColor = isOnGradient ? Colors.white : AppColors.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          if (onTap != null) {
            onTap!();
          } else {
            Navigator.maybePop(context);
          }
        },
        borderRadius: BorderRadius.circular(label != null ? 20 : 10),
        child: Ink(
          padding: EdgeInsets.symmetric(
            horizontal: label != null ? 12 : 9,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(label != null ? 20 : 10),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_back_ios_new_rounded,
                color: iconColor,
                size: 15,
              ),
              if (label != null) ...[
                const SizedBox(width: 5),
                Text(
                  label!,
                  style: TextStyle(
                    color: labelColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

enum AppBackButtonStyle { light, onGradient }
