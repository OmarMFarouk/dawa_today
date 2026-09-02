import 'package:dawa_today/components/search/card.dart';
import 'package:dawa_today/components/general/empty_widget.dart';
import 'package:dawa_today/components/general/snackbar.dart';
import 'package:dawa_today/enums/forms.dart';
import 'package:dawa_today/enums/categories.dart';
import 'package:dawa_today/screens/scanner.dart';
import 'package:dawa_today/src/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../blocs/products_bloc/products_cubit.dart';
import '../../blocs/products_bloc/products_states.dart';
import '../components/search/skeleton.dart';
import '../components/general/back_button.dart';
import '../src/app_navigator.dart';

class DrugSearchScreen extends StatefulWidget {
  const DrugSearchScreen({super.key});

  @override
  State<DrugSearchScreen> createState() => _DrugSearchScreenState();
}

class _DrugSearchScreenState extends State<DrugSearchScreen> {
  // Filter state
  String _statusFilter = 'all'; // all | available | shortage
  DrugCategoryEnum _categoryFilter = DrugCategoryEnum.all;
  DrugFormsEnum _formFilter = DrugFormsEnum.all;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsStates>(
      listener: (context, state) async {
        if (state is ProductsFailure) {
          MySnackBar.show(context: context, isAlert: true, text: state.msg);
        }
      },
      builder: (context, state) {
        final cubit = context.read<ProductsCubit>();
        return SafeArea(
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: AppColors.backGround,
            body: Column(
              children: [
                // Fixed search + filter header
                _buildSearchHeader(context, cubit),

                // Results list
                Expanded(child: _buildResults(context, cubit, state)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchHeader(BuildContext context, ProductsCubit cubit) {
    final resultCount = cubit.drugSearchList.length;
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AppBackButton(),

                const Row(
                  spacing: 6,
                  children: [
                    Icon(
                      Icons.filter_alt_outlined,
                      color: AppColors.primary,
                      size: 18,
                    ),
                    Text(
                      'Drug Search',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),

                Text(
                  '$resultCount results',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Search field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.backGround,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      border: Border.all(color: AppColors.grey, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Icon(
                          Icons.search,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: cubit.searchCont,
                            onChanged: (val) {
                              setState(() {});
                              if (val.isEmpty) {
                                cubit.clear();
                                return;
                              }
                              cubit.fetchApiDrugs();
                            },
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search drug name, active element...',
                              hintStyle: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (cubit.searchCont.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              cubit.searchCont.clear();
                              cubit.clear();
                              setState(() {});
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.textMuted,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                        // Inside the search bar container, after the clear button
                      ],
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 5),
                    child: InkWell(
                      onTap: () => AppNavigator.push(
                        context,
                        BarcodeScannerScreen(
                          onDetect: (s) {
                            cubit.searchCont.text = s;
                            cubit.fetchApiDrugs();
                          },
                          hideDialog: true,
                        ),
                        NavigatorAnimation.fadeSlideAnimation,
                      ),
                      child: Ink(
                        height: 46,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 0,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.barcode_reader,
                            color: AppColors.backGround,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Status filter pills
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: [
                _buildStatusChip('all', 'All Status', null),
                _buildStatusChip(
                  'available',
                  'Available',
                  const Color(0xFF1B8A5A),
                ),
                _buildStatusChip('shortage', 'Shortages', AppColors.orange),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Category filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: DrugCategoryEnum.values.map((entry) {
                final isActive = _categoryFilter == entry;
                return GestureDetector(
                  onTap: () => setState(() {
                    _categoryFilter = entry;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isActive ? AppColors.primary : AppColors.divider,
                      ),
                    ),
                    child: Text(
                      entry.en,
                      style: TextStyle(
                        color: isActive
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 8),

          // Form filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: DrugFormsEnum.values.map((entry) {
                final isActive = _formFilter == entry;
                return GestureDetector(
                  onTap: () => setState(() {
                    _formFilter = entry;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : AppColors.chipBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      entry.en,
                      style: TextStyle(
                        color: isActive
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.divider),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String value, String label, Color? iconColor) {
    final isActive = _statusFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _statusFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? AppColors.textPrimary : AppColors.divider,
          ),
        ),
        child: Row(
          spacing: 5,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconColor != null)
              Icon(
                value == 'shortage'
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline_rounded,
                color: isActive ? Colors.white : iconColor,
                size: 14,
              ),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.textSecondary,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    ProductsCubit cubit,
    ProductsStates state,
  ) {
    if (state is ProductsLoading) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: 6,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: const ProductCardSkeleton(),
        ),
      );
    }

    // Apply filters
    var list = cubit.drugSearchList.where((p) {
      if (p == null) return false;
      if (_statusFilter == 'available' && p.hasShortage) return false;
      if (_statusFilter == 'shortage' && !p.hasShortage) return false;
      if (_categoryFilter != DrugCategoryEnum.all &&
          (p.category ?? '').toLowerCase() !=
              _categoryFilter.keyWord.toLowerCase()) {
        return false;
      }
      if (_formFilter != DrugFormsEnum.all) {
        final formEn = DrugFormsEnum.getEn(p.form ?? '');
        if (!formEn.toLowerCase().contains(_formFilter.en.toLowerCase())) {
          return false;
        }
      }
      return true;
    }).toList();

    if (cubit.searchCont.text.isNotEmpty && list.isEmpty) {
      return const EmptyWidget(
        icon: FontAwesomeIcons.magnifyingGlass,
        title: 'No results found',
      );
    }

    if (list.isEmpty) {
      return EmptyWidget(
        icon: FontAwesomeIcons.magnifyingGlass,
        title: "No matching drugs found",
        subTitle: "Try altering your search text or clearing filters above.",
        actionTitle: "Reset all filters",
        onAction: () {},
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = list[index]!;
        return ProductCard(product: product, index: index);
      },
    );
  }
}
