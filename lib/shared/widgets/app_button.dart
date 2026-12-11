import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/haptics.dart';

enum ButtonKind { filled, tonal, outline, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.kind = ButtonKind.filled,
    this.loading = false,
    this.expand = true,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonKind kind;
  final bool loading;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final (bg, fg, side) = switch (kind) {
      ButtonKind.filled => (AppColors.primary, Colors.white, BorderSide.none),
      ButtonKind.tonal => (pal.primarySoft, AppColors.primary, BorderSide.none),
      ButtonKind.outline => (
        Colors.transparent,
        pal.text,
        BorderSide(color: pal.border, width: 1.5),
      ),
      ButtonKind.danger => (pal.dangerSoft, AppColors.red, BorderSide.none),
    };
    final enabled = onPressed != null && !loading;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: 19),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
    return Opacity(
      opacity: enabled || loading ? 1 : .5,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: Rad.card, side: side),
        child: InkWell(
          borderRadius: Rad.card,
          onTap: enabled
              ? () {
                  Haptics.tap();
                  onPressed!();
                }
              : null,
          child: Container(
            height: compact ? 42 : 52,
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
            alignment: expand ? Alignment.center : null,
            child: DefaultTextStyle.merge(
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w700,
                fontSize: compact ? 14 : 15.5,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: fg),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
