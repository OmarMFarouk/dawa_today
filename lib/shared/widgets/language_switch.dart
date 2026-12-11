import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/haptics.dart';
import 'pressable.dart';

/// Two-way English / Arabic switch. Names stay in their own script so a
/// user can always find their language, whatever the app currently shows.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, this.compact = false});
  final bool compact;

  static const _options = [('en', 'English'), ('ar', 'العربية')];

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final current = context.locale.languageCode;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: pal.surfaceAlt,
        borderRadius: BorderRadius.circular(compact ? 20 : 14),
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          for (final (code, name) in _options)
            Expanded(
              flex: compact ? 0 : 1,
              child: Pressable(
                onTap: code == current
                    ? null
                    : () async {
                        Haptics.tap();
                        await context.setLocale(Locale(code));
                        // The new translations finish loading a beat after setLocale;
                        // static .tr() strings then need one full rebuild to pick them up.
                        await Future<void>.delayed(
                          const Duration(milliseconds: 350),
                        );
                        WidgetsBinding.instance.reassembleApplication();
                      },
                semanticLabel: name,
                child: AnimatedContainer(
                  duration: Dur.base,
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 14 : 12,
                    vertical: compact ? 7 : 10,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: code == current ? pal.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(compact ? 17 : 11),
                    boxShadow: code == current
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 13 : 14,
                      color: code == current
                          ? AppColors.primary
                          : pal.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
