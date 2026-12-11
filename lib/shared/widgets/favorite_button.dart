import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/haptics.dart';
import '../../data/models/product.dart';
import '../../features/library/library_cubit.dart';

/// Heart toggle. Updates instantly (optimistic) and bounces on save.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton(
    this.product, {
    super.key,
    this.size = 22,
    this.filledBackground = false,
  });
  final Product product;
  final double size;
  final bool filledBackground;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<LibraryCubit, bool>(
      (c) => c.state.isFavorite(product.id),
    );
    final pal = context.pal;
    return Semantics(
      button: true,
      label: saved ? 'Remove from saved'.tr() : 'Save drug'.tr(),
      child: InkResponse(
        radius: size,
        onTap: () {
          Haptics.confirm();
          final lib = context.read<LibraryCubit>();
          lib.toggleFavorite(product);
          if (saved) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Removed {}'.tr(args: [product.displayName])),
                  action: SnackBarAction(
                    label: 'Undo'.tr(),
                    onPressed: () => lib.restore(product),
                  ),
                ),
              );
          }
        },
        child: Container(
          width: size + 16,
          height: size + 16,
          decoration: filledBackground
              ? BoxDecoration(
                  color: pal.surface.withValues(alpha: .9),
                  shape: BoxShape.circle,
                )
              : null,
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: Dur.base,
            transitionBuilder: (c, a) => ScaleTransition(
              scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
              child: c,
            ),
            child: Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(saved),
              size: size,
              color: saved ? AppColors.red : pal.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
