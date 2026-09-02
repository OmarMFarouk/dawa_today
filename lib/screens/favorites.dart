import 'package:cached_network_image/cached_network_image.dart';
import 'package:dawa_today/components/general/empty_widget.dart';
import 'package:dawa_today/components/general/share_sheet.dart';
import 'package:dawa_today/src/app_db.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../blocs/products_bloc/products_cubit.dart';
import '../../blocs/products_bloc/products_states.dart';
import '../../components/general/snackbar.dart';
import '../models/drug_model.dart';
import 'details.dart';
import '../../src/app_colors.dart';
import '../../src/app_navigator.dart';
import '../components/general/back_button.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsStates>(
      listener: (context, state) async {
        if (state is ProductsFailure) {
          MySnackBar.show(context: context, isAlert: true, text: state.msg);
        }
        if (state is ProductsSuccess) {
          MySnackBar.show(context: context, isAlert: false, text: state.msg);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProductsCubit>();
        final favorites = AppDB.favoritesList.where((p) {
          if (_query.isEmpty) return true;
          return (p.name ?? '').toLowerCase().contains(_query.toLowerCase()) ||
              (p.active ?? '').toLowerCase().contains(_query.toLowerCase());
        }).toList();

        final totalCost = favorites.fold<double>(
          0,
          (sum, p) => sum + (p.price ?? 0),
        );

        return SafeArea(
          child: Scaffold(
            backgroundColor: AppColors.backGround,
            body: Column(
              children: [
                // Header section (fixed)
                _buildHeader(cubit, totalCost, favorites.length),

                // Items list
                Expanded(
                  child: favorites.isEmpty && _searchCtrl.text.isEmpty
                      ? EmptyWidget(
                          icon: Icons.favorite,
                          title: "No saved medications",
                          subTitle:
                              'Tap the heart icon on any drug card\nto save it here.',
                        )
                      : favorites.isEmpty && _searchCtrl.text.isNotEmpty
                      ? Center(
                          child: Text(
                            'No results for "$_query"',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          itemCount: favorites.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) => _buildFavoriteItem(
                            context,
                            favorites[index],
                            cubit,
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ProductsCubit cubit, double totalCost, int itemCount) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppBackButton(), // ← add this

              const Row(
                spacing: 6,
                children: [
                  Icon(Icons.favorite, color: AppColors.primary, size: 18),
                  Text(
                    'Saved Medications',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ],
              ),
              Text(
                '$itemCount items',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          // Search within favorites
          if (AppDB.favoritesList.isNotEmpty) ...[
            Container(
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.backGround,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 10),
                  const Icon(
                    Icons.search,
                    color: AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Search within favorites...',
                        hintStyle: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bundle cost + share button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () =>
                        ShareSheet.show(context, products: AppDB.favoritesList),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Share with Pharmacy',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'Estimated Bundle Cost:',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '${totalCost.toStringAsFixed(2)} EGP',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.divider),
          ],
        ],
      ),
    );
  }

  Widget _buildFavoriteItem(
    BuildContext context,
    Product product,
    ProductsCubit cubit,
  ) {
    return GestureDetector(
      onTap: () => AppNavigator.push(
        context,
        ProductDetailsScreen(product: product, fromApi: false),
        NavigatorAnimation.fadeSlideAnimation,
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          spacing: 12,
          children: [
            // Image
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.chipBg,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: product.image != null && product.image!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: product.image!,
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => const Icon(
                          FontAwesomeIcons.pills,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                      )
                    : const Icon(
                        FontAwesomeIcons.pills,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
              ),
            ),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Expanded(
                        child: Text(
                          product.name?.split('||').first ?? '',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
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
                  Row(
                    spacing: 8,
                    children: [
                      Text(
                        '${product.price?.toStringAsFixed(0)} EGP',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: product.hasShortage
                              ? AppColors.orange.withOpacity(0.1)
                              : AppColors.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.hasShortage ? 'Shortage' : 'Available',
                          style: TextStyle(
                            color: product.hasShortage
                                ? AppColors.orange
                                : AppColors.primary,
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

            // Delete button
            Column(
              spacing: 8,
              children: [
                if (product.form != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.chipBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      product.form!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ),

                GestureDetector(
                  onTap: () {
                    cubit.manageFavorites(product);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.red.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.red,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
