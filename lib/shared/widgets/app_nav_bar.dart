import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';

class NavItem {
  const NavItem(this.icon, this.activeIcon, this.label, {this.badge = 0});
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
}

/// Floating pill navigation. The selected tab grows to reveal its label while
/// the others shrink to icons; everything animates from one [index] value.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
  });
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  static const _height = 64.0;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.md),
        child: Container(
          height: _height,
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: pal.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? .35 : .08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              const pad = 6.0;
              final inner = c.maxWidth - pad * 2;
              final n = items.length;
              final selW = inner * .36;
              final otherW = (inner - selW) / (n - 1);
              double left(int i) =>
                  pad + (i <= index ? i * otherW : (i - 1) * otherW + selW);
              return Stack(
                children: [
                  for (var i = 0; i < n; i++)
                    AnimatedPositionedDirectional(
                      duration: Dur.base,
                      curve: Curves.easeOutCubic,
                      start: left(i),
                      width: i == index ? selW : otherW,
                      top: pad,
                      bottom: pad,
                      child: _Tab(
                        item: items[i],
                        selected: i == index,
                        onTap: () => onChanged(i),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.selected, required this.onTap});
  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: Dur.base,
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected ? pal.primarySoft : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _TabIcon(item: item, selected: selected),
                AnimatedSize(
                  duration: Dur.base,
                  curve: Curves.easeOutCubic,
                  alignment: AlignmentDirectional.centerStart,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 8,
                            end: 4,
                          ),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabIcon extends StatelessWidget {
  const _TabIcon({required this.item, required this.selected});
  final NavItem item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedScale(
          scale: selected ? 1.08 : 1,
          duration: Dur.base,
          curve: Curves.easeOutBack,
          child: FaIcon(
            selected ? item.activeIcon : item.icon,
            size: 19,
            color: selected ? AppColors.primary : pal.textMuted,
          ),
        ),
        if (item.badge > 0)
          PositionedDirectional(
            end: -9,
            top: -7,
            child: Container(
              constraints: const BoxConstraints(minWidth: 16),
              height: 16,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: pal.surface, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                item.badge > 99 ? '99+' : '${item.badge}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
