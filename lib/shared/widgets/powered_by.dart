import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import 'pressable.dart';

final barmajhaUri = Uri.parse('https://barmajha.com');

Future<void> openBarmajha() =>
    launchUrl(barmajhaUri, mode: LaunchMode.externalApplication);

/// "Powered by barmajha.com" credit; tapping opens the site.
class PoweredBy extends StatelessWidget {
  const PoweredBy({super.key, this.onDark = false});
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final base = onDark ? Colors.white70 : context.pal.textMuted;
    final accent = onDark ? Colors.white : AppColors.primary;
    return Pressable(
      onTap: openBarmajha,
      semanticLabel: 'Powered by barmajha.com. Opens website'.tr(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Text.rich(
          TextSpan(
            style: TextStyle(
              fontSize: 12.5,
              color: base,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(text: 'Powered by '.tr()),
              TextSpan(
                text: 'barmajha.com',
                style: TextStyle(color: accent, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
