import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/haptics.dart';
import '../library/library_cubit.dart';

/// Recent and frequent searches as one-tap chips. Long-press a chip to remove it.
class SearchHistory extends StatelessWidget {
  const SearchHistory({super.key, required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LibraryCubit>().state;
    final recent = s.recentSearches
        .where((t) => !s.frequentSearches.contains(t))
        .toList();
    if (s.recentSearches.isEmpty && s.frequentSearches.isEmpty)
      return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (s.frequentSearches.isNotEmpty) ...[
          _Heading(
            'Frequently searched'.tr(),
            icon: Icons.local_fire_department_rounded,
            color: AppColors.amber,
          ),
          _Chips(s.frequentSearches, onPick, context, accent: true),
        ],
        if (recent.isNotEmpty) ...[
          _Heading(
            'Recent'.tr(),
            icon: Icons.history_rounded,
            onClear: () => context.read<LibraryCubit>().clearSearches(),
          ),
          _Chips(recent, onPick, context),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {required this.icon, this.color, this.onClear});
  final String text;
  final IconData icon;
  final Color? color;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, Sp.lg, 0, Sp.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color ?? pal.textMuted),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const Spacer(),
          if (onClear != null)
            GestureDetector(
              onTap: onClear,
              child: Text(
                'Clear'.tr(),
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips(this.terms, this.onPick, this.ctx, {this.accent = false});
  final List<String> terms;
  final ValueChanged<String> onPick;
  final BuildContext ctx;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final t in terms)
          GestureDetector(
            onTap: () {
              Haptics.tap();
              onPick(t);
            },
            onLongPress: () {
              Haptics.confirm();
              ctx.read<LibraryCubit>().removeSearch(t);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: accent ? pal.primarySoft : pal.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: accent ? Colors.transparent : pal.border,
                ),
              ),
              child: Text(
                t,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: accent ? AppColors.primary : pal.text,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
