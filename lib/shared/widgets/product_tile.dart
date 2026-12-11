import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/formatters.dart';
import '../../data/models/product.dart';
import 'favorite_button.dart';
import 'pill.dart';
import 'pressable.dart';
import 'product_image.dart';
import 'shimmer.dart';

/// Price with an optional change badge. Reused by tiles, details and compare.
class PriceLabel extends StatelessWidget {
  const PriceLabel(this.product, {super.key, this.large = false});
  final Product product;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final up = product.priceChangePct > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          egp(product.price),
          style: TextStyle(
            fontSize: large ? 24 : 15,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
            letterSpacing: -.2,
          ),
        ),
        if (product.hasPriceChange)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  up
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: large ? 15 : 12,
                  color: up ? AppColors.red : AppColors.green,
                ),
                Text(
                  '${product.priceChangePct.abs().toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: large ? 13 : 11,
                    fontWeight: FontWeight.w700,
                    color: up ? AppColors.red : AppColors.green,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  egp(product.oldPrice),
                  style: TextStyle(
                    fontSize: large ? 12.5 : 11,
                    color: pal.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class ShortagePill extends StatelessWidget {
  const ShortagePill({super.key});
  @override
  Widget build(BuildContext context) => Pill(
    'Shortage'.tr(),
    color: const Color(0xFFB45309),
    background: context.pal.warningSoft,
    icon: Icons.warning_amber_rounded,
  );
}

/// Standard result row used in search, saved, scan results and pickers.
class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.onTap,
    this.onImageTap,
    this.trailing,
    this.badge,
    this.showFavorite = true,
    this.highlight,
    this.heroScope,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onImageTap;
  final Widget? trailing;

  /// Small extra pill shown next to the shortage badge (e.g. savings).
  final Widget? badge;
  final bool showFavorite;

  /// Optional text to emphasise inside the name (the search query).
  final String? highlight;

  /// Unique per screen so tabs kept alive together never share a Hero tag.
  final String? heroScope;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final meta = [
      if (product.form?.isNotEmpty == true) product.form!,
      if (product.company?.isNotEmpty == true) product.company!,
    ];
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(Sp.md),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: Rad.card,
          border: Border.all(color: pal.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: onImageTap,
              child: heroScope == null
                  ? ProductImage(product, size: 68)
                  : Hero(
                      tag: '$heroScope-${product.id}',
                      child: ProductImage(product, size: 68),
                    ),
            ),
            const SizedBox(width: Sp.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Name(product.displayName, highlight: highlight),
                  if (product.arabicName != null)
                    Text(
                      product.arabicName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: pal.textSecondary,
                      ),
                    ),
                  if (meta.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        meta.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: pal.textMuted),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (product.shortage) const ShortagePill(),
                      if (badge != null) badge!,
                      const Spacer(),
                      PriceLabel(product),
                    ],
                  ),
                ],
              ),
            ),
            if (trailing != null)
              trailing!
            else if (showFavorite)
              FavoriteButton(product, size: 20),
          ],
        ),
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name(this.text, {this.highlight});
  final String text;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.25,
    );
    final q = highlight?.trim().toLowerCase() ?? '';
    final i = q.length < 2 ? -1 : text.toLowerCase().indexOf(q);
    if (i < 0) {
      return Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, i)),
          TextSpan(
            text: text.substring(i, i + q.length),
            style: const TextStyle(color: AppColors.primary),
          ),
          TextSpan(text: text.substring(i + q.length)),
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}

class ProductTileSkeleton extends StatelessWidget {
  const ProductTileSkeleton({super.key});
  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Container(
      padding: const EdgeInsets.all(Sp.md),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: Rad.card,
        border: Border.all(color: pal.border),
      ),
      child: const Row(
        children: [
          Skeleton(width: 68, height: 68, radius: 12),
          SizedBox(width: Sp.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 150, height: 15),
                SizedBox(height: 8),
                Skeleton(width: 90, height: 12),
                SizedBox(height: 14),
                Row(
                  children: [
                    Skeleton(width: 60, height: 18, radius: 9),
                    Spacer(),
                    Skeleton(width: 54, height: 16),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A shimmering list of tile skeletons.
class ProductListSkeleton extends StatelessWidget {
  const ProductListSkeleton({
    super.key,
    this.count = 6,
    this.padding = Sp.page,
  });
  final int count;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Shimmer(
    child: ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: Sp.md),
      itemBuilder: (_, __) => const ProductTileSkeleton(),
    ),
  );
}
