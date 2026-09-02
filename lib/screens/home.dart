import 'package:dawa_today/blocs/products_bloc/products_cubit.dart';
import 'package:dawa_today/blocs/products_bloc/products_states.dart';
import 'package:dawa_today/screens/search.dart';
import 'package:dawa_today/screens/favorites.dart';
import 'package:dawa_today/screens/ocr.dart';
import 'package:dawa_today/src/app_assets.dart';
import 'package:dawa_today/src/app_colors.dart';
import 'package:dawa_today/src/app_db.dart';
import 'package:dawa_today/src/app_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../enums/categories.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsStates>(
      builder: (context, state) {
        final cubit = context.read<ProductsCubit>();
        return SafeArea(
          child: Scaffold(
            backgroundColor: AppColors.backGround,
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(context, cubit)),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: _buildAiBanner(context),
                  ),
                ),

                // Market Shortage Watch
                // SliverToBoxAdapter(
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: 16,
                //       vertical: 8,
                //     ),
                //     child: _buildShortageSection(context, cubit),
                //   ),
                // ),

                // Category Grid
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: _CategoryGrid(cubit: cubit),
                  ),
                ),

                // Popular Economic Alternatives
                // SliverToBoxAdapter(
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(
                //       horizontal: 16,
                //       vertical: 8,
                //     ),
                //     child: _buildPopularAlternatives(context, cubit),
                //   ),
                // ),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, ProductsCubit cubit) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
        gradient: LinearGradient(
          colors: AppColors.primaryGradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Column(
              spacing: 12,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                7,
                (r) => Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      7,
                      (r) => Container(
                        width: 3,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppColors.backGround.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14,
            children: [
              // Top row: avatar + title + saved button
              Row(
                children: [
                  // Logo icon box
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Center(child: Image.asset(AppAssets.logo)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 1,
                      children: [
                        RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Dawa ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              TextSpan(
                                text: 'Today',
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Text(
                          'Egyptian Drugs Reference',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Saved pill button
                  Stack(
                    children: [
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          onTap: () => AppNavigator.push(
                            context,
                            FavoritesScreen(),
                            NavigatorAnimation.fadeSlideAnimation,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ),
                            child: const Row(
                              spacing: 5,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.favorite,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                Text(
                                  'Saved',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      if (AppDB.favoritesList.isNotEmpty)
                        Positioned(
                          bottom: 4,
                          left: 9,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${AppDB.favoritesList.length}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 7,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),

              // Search bar
              GestureDetector(
                onTap: () => AppNavigator.push(
                  context,
                  DrugSearchScreen(),
                  NavigatorAnimation.fadeSlideAnimation,
                ),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Icon(Icons.search, color: AppColors.textMuted, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Search drug name, active element...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.all(5),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 0,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Center(
                          child: Text(
                            'Search',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (cubit.searchesList.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 14,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Recent Searches:',
                          style: TextStyle(
                            color: AppColors.mintGreen,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => cubit.clearSearches(),
                            child: Text(
                              'Clear',
                              style: TextStyle(
                                color: AppColors.mintGreen,
                                decoration: TextDecoration.underline,
                                decorationThickness: 2,
                                decorationColor: AppColors.mintGreen,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    Wrap(
                      runSpacing: 7,
                      spacing: 5,
                      children: cubit.searchesList
                          .take(3)
                          .map(
                            (r) => Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              child: InkWell(
                                onTap: () {
                                  cubit.searchCont.text = r;
                                  cubit.fetchApiDrugs();
                                  AppNavigator.push(
                                    context,
                                    DrugSearchScreen(),
                                    NavigatorAnimation.fadeSlideAnimation,
                                  );
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Ink(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    r,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAiBanner(BuildContext context) {
    return GestureDetector(
      onTap: () => AppNavigator.push(
        context,
        OCRScanScreen(),
        NavigatorAnimation.fadeSlideAnimation,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: AppColors.promoBannerGradient,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.document_scanner_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B35),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'AI OCR',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Text(
                        'New & Free',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                  const Text(
                    'Read Prescription via AI ✨',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const Text(
                    'Scan handwritten doctor orders to identify medicines instantly.',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Try AI Scanner Now →',
                    style: TextStyle(
                      color: Color(0xFFFFD77A),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget _buildShortageSection(BuildContext context, ProductsCubit cubit) {
  //   // Sample shortage items — in production these come from cubit
  //   final shortageItems = cubit.drugSearchList
  //       .where((p) => p != null && p.hasShortage)
  //       .take(3)
  //       .toList();

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Row(
  //             spacing: 6,
  //             children: const [
  //               Icon(Icons.circle, color: AppColors.orange, size: 8),
  //               Text(
  //                 'Market Shortage Watch',
  //                 style: TextStyle(
  //                   color: AppColors.textPrimary,
  //                   fontWeight: FontWeight.bold,
  //                   fontSize: 15,
  //                 ),
  //               ),
  //             ],
  //           ),

  //           TextButton(
  //             onPressed: () {},
  //             style: TextButton.styleFrom(
  //               padding: EdgeInsets.zero,
  //               minimumSize: Size.zero,
  //               tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  //             ),
  //             child: const Text(
  //               'View All',
  //               style: TextStyle(
  //                 color: AppColors.primary,
  //                 fontWeight: FontWeight.w600,
  //                 fontSize: 13,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 10),
  //       if (shortageItems.isEmpty)
  //         _buildShortageCardStatic(
  //           'Augmentin 1g',
  //           'Amoxicillin 875mg + Clavulanic Acid 125mg',
  //           '132.5 EGP',
  //           null,
  //         )
  //       else
  //         ...shortageItems.map(
  //           (p) => _buildShortageCardStatic(
  //             p!.name ?? '',
  //             p.active ?? '',
  //             '${p.price?.toStringAsFixed(1)} EGP',
  //             null,
  //           ),
  //         ),
  //       if (shortageItems.isEmpty) ...[
  //         _buildShortageCardStatic(
  //           'Panadol Extra 500mg',
  //           'Paracetamol 500mg + Caffeine 65mg',
  //           '45 EGP',
  //           null,
  //         ),
  //         _buildShortageCardStatic(
  //           'Concor 5mg',
  //           'Bisoprolol Fumarate 5mg',
  //           '68 EGP',
  //           null,
  //         ),
  //       ],
  //     ],
  //   );
  // }

  // Widget _buildShortageCardStatic(
  //   String name,
  //   String active,
  //   String price,
  //   String? img,
  // ) {
  //   return Container(
  //     margin: const EdgeInsets.only(bottom: 8),
  //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(12),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.04),
  //           blurRadius: 8,
  //           offset: const Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Row(
  //       children: [
  //         // Drug image placeholder
  //         Container(
  //           width: 46,
  //           height: 46,
  //           decoration: BoxDecoration(
  //             color: AppColors.chipBg,
  //             borderRadius: BorderRadius.circular(10),
  //           ),
  //           child: const Icon(
  //             FontAwesomeIcons.pills,
  //             color: AppColors.textMuted,
  //             size: 18,
  //           ),
  //         ),
  //         const SizedBox(width: 10),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             spacing: 2,
  //             children: [
  //               Row(
  //                 spacing: 6,
  //                 children: [
  //                   Text(
  //                     name,
  //                     style: const TextStyle(
  //                       fontWeight: FontWeight.bold,
  //                       fontSize: 13,
  //                       color: AppColors.textPrimary,
  //                     ),
  //                   ),
  //                   Container(
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 6,
  //                       vertical: 2,
  //                     ),
  //                     decoration: BoxDecoration(
  //                       color: AppColors.orange.withOpacity(0.12),
  //                       borderRadius: BorderRadius.circular(6),
  //                     ),
  //                     child: const Text(
  //                       'Shortage',
  //                       style: TextStyle(
  //                         color: AppColors.orange,
  //                         fontSize: 10,
  //                         fontWeight: FontWeight.bold,
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               Text(
  //                 active,
  //                 style: const TextStyle(
  //                   color: AppColors.textSecondary,
  //                   fontSize: 11,
  //                 ),
  //               ),
  //               Row(
  //                 spacing: 8,
  //                 children: [
  //                   Text(
  //                     price,
  //                     style: const TextStyle(
  //                       color: AppColors.primary,
  //                       fontWeight: FontWeight.bold,
  //                       fontSize: 13,
  //                     ),
  //                   ),
  //                   const Text(
  //                     'Alternatives ready',
  //                     style: TextStyle(color: AppColors.primary, fontSize: 11),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //         const Icon(
  //           Icons.arrow_forward_ios_rounded,
  //           size: 14,
  //           color: AppColors.textMuted,
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildPopularAlternatives(BuildContext context, ProductsCubit cubit) {
  //   // Use from cubit if available, else show placeholders
  //   final items = cubit.drugSearchList
  //       .where((p) => p != null && !p.hasShortage)
  //       .take(4)
  //       .toList();

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       const Row(
  //         spacing: 6,
  //         children: [
  //           Icon(Icons.circle, color: AppColors.orange, size: 8),
  //           Text(
  //             'Recently Viewed',
  //             style: TextStyle(
  //               color: AppColors.textPrimary,
  //               fontWeight: FontWeight.bold,
  //               fontSize: 15,
  //             ),
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 12),
  //       if (items.isEmpty)
  //         _buildStaticAlternativesGrid(context)
  //       else
  //         GridView.builder(
  //           shrinkWrap: true,
  //           physics: const NeverScrollableScrollPhysics(),
  //           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //             crossAxisCount: 2,
  //             mainAxisSpacing: 12,
  //             crossAxisSpacing: 12,
  //             childAspectRatio: 0.9,
  //           ),
  //           itemCount: items.length,
  //           itemBuilder: (context, index) {
  //             final p = items[index]!;
  //             return _buildAlternativeCard(context, p);
  //           },
  //         ),
  //     ],
  //   );
  // }

  // Widget _buildStaticAlternativesGrid(BuildContext context) {
  //   final statics = [
  //     {
  //       'name': 'Hibiotic 1g',
  //       'company': 'Amoun Pharma',
  //       'price': '104 EGP',
  //       'category': 'Antibiotics',
  //     },
  //     {
  //       'name': 'Abimol Extra 500mg',
  //       'company': 'Kahira Pharma',
  //       'price': '22 EGP',
  //       'category': 'Analgesics & Antipyretics',
  //     },
  //     {
  //       'name': 'Congestal',
  //       'company': 'Sigma Pharma',
  //       'price': '36 EGP',
  //       'category': 'Cold & Flu',
  //     },
  //   ];
  //   return GridView.builder(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //       crossAxisCount: 2,
  //       mainAxisSpacing: 12,
  //       crossAxisSpacing: 12,
  //       childAspectRatio: 0.88,
  //     ),
  //     itemCount: statics.length,
  //     itemBuilder: (context, index) {
  //       final item = statics[index];
  //       return Container(
  //         decoration: BoxDecoration(
  //           color: Colors.white,
  //           borderRadius: BorderRadius.circular(14),
  //           boxShadow: [
  //             BoxShadow(
  //               color: Colors.black.withOpacity(0.05),
  //               blurRadius: 8,
  //               offset: const Offset(0, 2),
  //             ),
  //           ],
  //         ),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             // Image area
  //             Expanded(
  //               child: Container(
  //                 decoration: BoxDecoration(
  //                   color: AppColors.chipBg,
  //                   borderRadius: const BorderRadius.vertical(
  //                     top: Radius.circular(14),
  //                   ),
  //                 ),
  //                 child: const Center(
  //                   child: Icon(
  //                     FontAwesomeIcons.pills,
  //                     color: AppColors.textMuted,
  //                     size: 32,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //             // Info
  //             Padding(
  //               padding: const EdgeInsets.all(10),
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 spacing: 2,
  //                 children: [
  //                   Container(
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 6,
  //                       vertical: 2,
  //                     ),
  //                     decoration: BoxDecoration(
  //                       color: AppColors.primary.withOpacity(0.1),
  //                       borderRadius: BorderRadius.circular(6),
  //                     ),
  //                     child: Text(
  //                       item['category']!,
  //                       style: const TextStyle(
  //                         color: AppColors.primary,
  //                         fontSize: 9,
  //                         fontWeight: FontWeight.w600,
  //                       ),
  //                     ),
  //                   ),
  //                   Text(
  //                     item['name']!,
  //                     style: const TextStyle(
  //                       fontWeight: FontWeight.bold,
  //                       fontSize: 13,
  //                       color: AppColors.textPrimary,
  //                     ),
  //                   ),
  //                   Text(
  //                     item['company']!,
  //                     style: const TextStyle(
  //                       color: AppColors.textSecondary,
  //                       fontSize: 11,
  //                     ),
  //                   ),
  //                   Row(
  //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                     children: [
  //                       Text(
  //                         item['price']!,
  //                         style: const TextStyle(
  //                           color: AppColors.primary,
  //                           fontWeight: FontWeight.bold,
  //                           fontSize: 13,
  //                         ),
  //                       ),
  //                       const Text(
  //                         'Details →',
  //                         style: TextStyle(
  //                           color: AppColors.primary,
  //                           fontSize: 11,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  // Widget _buildAlternativeCard(BuildContext context, Product p) {
  //   return GestureDetector(
  //     onTap: () => AppNavigator.push(
  //       context,
  //       ProductDetailsScreen(product: p, fromApi: true),
  //       NavigatorAnimation.fadeSlideAnimation,
  //     ),
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.circular(14),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.black.withOpacity(0.05),
  //             blurRadius: 8,
  //             offset: const Offset(0, 2),
  //           ),
  //         ],
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Expanded(
  //             child: ClipRRect(
  //               borderRadius: const BorderRadius.vertical(
  //                 top: Radius.circular(14),
  //               ),
  //               child: p.image != null && p.image!.isNotEmpty
  //                   ? CachedNetworkImage(
  //                       imageUrl: p.image!,
  //                       fit: BoxFit.cover,
  //                       width: double.infinity,
  //                     )
  //                   : Container(
  //                       color: AppColors.chipBg,
  //                       child: const Center(
  //                         child: Icon(
  //                           FontAwesomeIcons.pills,
  //                           color: AppColors.textMuted,
  //                           size: 28,
  //                         ),
  //                       ),
  //                     ),
  //             ),
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.all(10),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               spacing: 2,
  //               children: [
  //                 if (p.category != null)
  //                   Container(
  //                     padding: const EdgeInsets.symmetric(
  //                       horizontal: 6,
  //                       vertical: 2,
  //                     ),
  //                     decoration: BoxDecoration(
  //                       color: AppColors.primary.withOpacity(0.1),
  //                       borderRadius: BorderRadius.circular(6),
  //                     ),
  //                     child: Text(
  //                       p.category!,
  //                       style: const TextStyle(
  //                         color: AppColors.primary,
  //                         fontSize: 9,
  //                       ),
  //                     ),
  //                   ),
  //                 Text(
  //                   p.name?.split('||').first ?? '',
  //                   style: const TextStyle(
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 13,
  //                     color: AppColors.textPrimary,
  //                   ),
  //                   maxLines: 1,
  //                   overflow: TextOverflow.ellipsis,
  //                 ),
  //                 if (p.company != null)
  //                   Text(
  //                     p.company!,
  //                     style: const TextStyle(
  //                       color: AppColors.textSecondary,
  //                       fontSize: 11,
  //                     ),
  //                   ),
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     Text(
  //                       '${p.price?.toStringAsFixed(0)} EGP',
  //                       style: const TextStyle(
  //                         color: AppColors.primary,
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 13,
  //                       ),
  //                     ),
  //                     const Text(
  //                       'Details →',
  //                       style: TextStyle(
  //                         color: AppColors.primary,
  //                         fontSize: 11,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
// Replace _buildCategoryGrid with this stateful widget
// Drop it anywhere in home.dart as a separate widget class

class _CategoryGrid extends StatefulWidget {
  final ProductsCubit cubit;
  const _CategoryGrid({required this.cubit});

  @override
  State<_CategoryGrid> createState() => _CategoryGridState();
}

class _CategoryGridState extends State<_CategoryGrid> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final all = DrugCategoryEnum.list;
    final visible = _expanded ? all : all.take(6).toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              spacing: 6,
              children: [
                Icon(
                  Icons.verified_user_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
                Text(
                  'Categories Guide',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                _expanded ? 'View Less' : 'View All',
                style: TextStyle(
                  color: AppColors.primary,
                  decoration: TextDecoration.underline,
                  decorationThickness: 2,
                  decorationColor: AppColors.primary,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.1,
          ),
          itemCount: visible.length,
          itemBuilder: (context, index) {
            final cat = visible[index];

            return GestureDetector(
              onTap: () {
                widget.cubit.fetchByCats(cat.keyWord);
                AppNavigator.push(
                  context,
                  DrugSearchScreen(),
                  NavigatorAnimation.fadeSlideAnimation,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 6,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Icon(
                          cat.icon,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Text(
                      cat.en,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
