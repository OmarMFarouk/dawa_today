import 'package:cached_network_image/cached_network_image.dart';
import 'package:dawa_today/screens/details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../blocs/products_bloc/products_cubit.dart';
import '../../enums/forms.dart';
import '../../models/drug_model.dart';
import '../../src/app_colors.dart';
import '../../src/app_navigator.dart';
import '../general/image_dialog.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.index});
  final Product product;
  final int index;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
        AppNavigator.push(
          context,
          ProductDetailsScreen(product: product, fromApi: false),
          NavigatorAnimation.fadeSlideAnimation,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          spacing: 12,
          children: [
            // Drug image + shortage badge
            Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onTap: () {
                    if (product.image != null && product.image!.isNotEmpty) {
                      ImageDialog.show(context, product.image);
                    }
                  },
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: AppColors.chipBg,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: product.image != null && product.image!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: product.image!,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => const Icon(
                                FontAwesomeIcons.pills,
                                color: AppColors.textMuted,
                                size: 24,
                              ),
                            )
                          : const Icon(
                              FontAwesomeIcons.pills,
                              color: AppColors.textMuted,
                              size: 24,
                            ),
                    ),
                  ),
                ),
                // Shortage label overlaid top-left
                if (product.hasShortage)
                  Positioned(
                    top: -6,
                    left: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'SCARCE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Middle info column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  // Category + form chips
                  Wrap(
                    spacing: 4,
                    children: [
                      if (product.form != null && product.form!.isNotEmpty)
                        _chip(DrugFormsEnum.getEn(product.form!)),
                      if (product.category != null &&
                          product.category!.isNotEmpty)
                        _chip(product.category!),
                    ],
                  ),

                  // Drug name
                  Text(
                    product.name?.split('||').first ?? '',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Active ingredient
                  if (product.active != null)
                    Text(
                      product.active!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                  // Price + status/action row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${product.price?.toStringAsFixed(0)} EGP',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      product.hasShortage
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.orange.withOpacity(0.4),
                                ),
                              ),
                              child: const Text(
                                'Find Alternative',
                                style: TextStyle(
                                  color: AppColors.orange,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Available',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                    ],
                  ),
                ],
              ),
            ),

            // Favorite button (right side)
            GestureDetector(
              onTap: () =>
                  context.read<ProductsCubit>().manageFavorites(product),
              child: Icon(
                product.isFavorite
                    ? Icons.favorite
                    : Icons.favorite_border_rounded,
                color: product.isFavorite ? AppColors.red : AppColors.textMuted,
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.chipBg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
      ),
    );
  }
}
