import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import 'pressable.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(Sp.lg),
    this.color,
    this.radius,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final r = BorderRadius.circular(radius ?? Rad.md);
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? pal.surface,
        borderRadius: r,
        border: Border.all(color: pal.border),
      ),
      child: child,
    );
    return onTap == null
        ? box
        : Pressable(onTap: onTap, haptic: true, child: box);
  }
}
