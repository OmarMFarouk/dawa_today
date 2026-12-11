import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/haptics.dart';
import '../../data/models/drug_category.dart';
import '../../data/models/product.dart';
import '../../core/util/formatters.dart';
import '../../shared/widgets/chevron.dart';
import '../../shared/widgets/offline_banner.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/product_image.dart';
import '../../shared/widgets/search_field.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/shimmer.dart';
import '../details/details_screen.dart';
import 'catalog_update_chip.dart';
import '../library/library_cubit.dart';
import '../search/search_screen.dart';
import '../tools/tools_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenSaved});
  final VoidCallback onOpenSaved;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            _Header(onOpenSaved: onOpenSaved),
            const SliverToBoxAdapter(child: OfflineBanner()),
            const SliverToBoxAdapter(child: SizedBox(height: Sp.lg)),
            const SliverToBoxAdapter(child: _Tools()),
            SliverToBoxAdapter(child: _Basket(onTap: onOpenSaved)),
            const SliverToBoxAdapter(child: SizedBox(height: Sp.xl)),
            const SliverToBoxAdapter(child: _Searches()),
            const SliverToBoxAdapter(child: _Recents()),
            const SliverToBoxAdapter(child: _Categories()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(Sp.xl),
                child: Text(
                  'Prices follow official listings. For information only; not a substitute for a doctor or pharmacist.'
                      .tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.pal.textMuted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full hero at the top; collapses into a slim pinned bar with search access.
class _Header extends StatelessWidget {
  const _Header({required this.onOpenSaved});
  final VoidCallback onOpenSaved;

  static const _bar = 56.0;
  static const _hero = 100.0;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final collapsed = top + _bar;
    final expanded = top + _bar + _hero;
    return SliverAppBar(
      pinned: true,
      automaticallyImplyLeading: false,
      toolbarHeight: _bar,
      expandedHeight: expanded,
      backgroundColor: AppColors.primaryDark,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      flexibleSpace: LayoutBuilder(
        builder: (context, c) {
          final t = ((c.maxHeight - collapsed) / (expanded - collapsed)).clamp(
            0.0,
            1.0,
          );
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.primaryGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Stack(
              children: [
                // Slim bar, fades in as the hero leaves.
                Positioned(
                  left: Sp.lg,
                  right: Sp.sm,
                  top: top,
                  height: _bar,
                  child: IgnorePointer(
                    ignoring: t > .5,
                    child: Opacity(
                      opacity: (1 - t * 1.6).clamp(0.0, 1.0),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Image.asset('assets/images/logo.png'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Dawa Today'.tr(),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.3,
                              ),
                            ),
                          ),
                          _BarIcon(
                            FontAwesomeIcons.magnifyingGlass,
                            'Search'.tr(),
                            () => Navigator.push(context, SearchScreen.route()),
                          ),
                          _BarIcon(
                            FontAwesomeIcons.barcode,
                            'Scan barcode'.tr(),
                            () => tools[1].open(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Hero, fades out as it scrolls under the bar.
                Positioned(
                  left: Sp.lg,
                  right: Sp.lg,
                  top: top + Sp.md,
                  child: IgnorePointer(
                    ignoring: t < .5,
                    child: Opacity(
                      opacity: ((t - .35) / .65).clamp(0.0, 1.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: .18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Image.asset('assets/images/logo.png'),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dawa Today'.tr(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -.3,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'EG drugs index'.tr(),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              const CatalogUpdateChip(),
                            ],
                          ),
                          const SizedBox(height: Sp.lg),
                          Text(
                            'Find any drug, price\nand cheaper alternative'
                                .tr(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.4,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: Sp.md),
                          AppSearchField(
                            readOnly: true,
                            onTap: () =>
                                Navigator.push(context, SearchScreen.route()),
                            actions: [
                              Pressable(
                                haptic: true,
                                semanticLabel: 'Scan barcode'.tr(),
                                onTap: () => tools[1].open(context),
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: context.pal.primarySoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    FontAwesomeIcons.barcode,
                                    size: 17,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BarIcon extends StatelessWidget {
  const _BarIcon(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    haptic: true,
    onTap: onTap,
    semanticLabel: label,
    child: SizedBox(
      width: 44,
      height: 44,
      child: Icon(icon, size: 17, color: Colors.white),
    ),
  );
}

class _Tools extends StatelessWidget {
  const _Tools();

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final scan = tools[0];
    return Padding(
      padding: Sp.page,
      child: Column(
        children: [
          Pressable(
            haptic: true,
            onTap: () => scan.open(context),
            child: Container(
              padding: const EdgeInsets.all(Sp.lg),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.indigo, AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(Rad.lg),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Scan a prescription'.tr(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Photo in, every drug and price out.'.tr(),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .82),
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Sp.md),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(scan.icon, color: Colors.white, size: 22),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sp.sm),
          Row(
            children: [
              for (var i = 1; i < tools.length; i++) ...[
                if (i > 1) const SizedBox(width: Sp.sm),
                Expanded(
                  child: Pressable(
                    haptic: true,
                    onTap: () => tools[i].open(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        color: pal.surface,
                        borderRadius: Rad.card,
                        border: Border.all(color: pal.border),
                      ),
                      child: Row(
                        children: [
                          Icon(tools[i].icon, color: tools[i].color, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              [
                                '',
                                'Barcode'.tr(),
                                'Compare'.tr(),
                                'Cheaper'.tr(),
                              ][i],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Saved-basket summary; hidden until something is saved.
class _Basket extends StatelessWidget {
  const _Basket({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LibraryCubit>().state;
    if (s.favorites.isEmpty) return const SizedBox.shrink();
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.md, Sp.lg, 0),
      child: Pressable(
        haptic: true,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Sp.lg, vertical: 14),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: Rad.card,
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              const Icon(
                FontAwesomeIcons.solidHeart,
                size: 16,
                color: AppColors.red,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${s.favorites.length} saved · ${egp(s.favoritesTotal)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                'Open'.tr(),
                style: TextStyle(
                  color: pal.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              Chevron(size: 12, color: pal.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Searches extends StatelessWidget {
  const _Searches();

  static const _starters = [
    'Panadol',
    'Augmentin',
    'Cataflam',
    'Concor',
    'Antinal',
    'Vitamin D',
  ];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LibraryCubit>().state;
    final pal = context.pal;
    final frequent = s.frequentSearches;
    final recent = s.recentSearches
        .where((t) => !frequent.contains(t))
        .take(6)
        .toList();
    final hasHistory = frequent.isNotEmpty || recent.isNotEmpty;
    if (!s.loaded) return const SizedBox.shrink();

    Widget chip(String t, {bool hot = false}) => Pressable(
      haptic: true,
      onTap: () => Navigator.push(context, SearchScreen.route(query: t)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: hot ? pal.primarySoft : pal.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: hot ? Colors.transparent : pal.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hot) ...[
              const Icon(
                FontAwesomeIcons.fire,
                size: 12,
                color: AppColors.amber,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              t,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: hot ? AppColors.primary : pal.text,
              ),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            hasHistory ? 'Your searches'.tr() : 'Popular searches'.tr(),
            action: hasHistory ? 'Clear'.tr() : null,
            onAction: () {
              Haptics.confirm();
              context.read<LibraryCubit>().clearSearches();
            },
          ),
          const SizedBox(height: Sp.sm),
          Padding(
            padding: Sp.page,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (hasHistory) ...[
                  for (final t in frequent) chip(t, hot: true),
                  for (final t in recent) chip(t),
                ] else
                  for (final t in _starters) chip(t),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Recents extends StatelessWidget {
  const _Recents();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LibraryCubit>().state;
    if (!s.loaded) {
      return const Padding(
        padding: EdgeInsets.only(bottom: Sp.xl),
        child: Shimmer(
          child: Padding(
            padding: Sp.page,
            child: Row(
              children: [
                Skeleton(width: 140, height: 150, radius: 16),
                SizedBox(width: Sp.md),
                Skeleton(width: 140, height: 150, radius: 16),
              ],
            ),
          ),
        ),
      );
    }
    if (s.recents.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            'Recently viewed'.tr(),
            action: 'Clear'.tr(),
            onAction: () => context.read<LibraryCubit>().clearRecents(),
          ),
          const SizedBox(height: Sp.sm),
          SizedBox(
            height: 168,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: Sp.page,
              itemCount: s.recents.length,
              separatorBuilder: (_, __) => const SizedBox(width: Sp.md),
              itemBuilder: (_, i) => _RecentCard(s.recents[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentCard extends StatelessWidget {
  const _RecentCard(this.product);
  final Product product;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Pressable(
      onTap: () => Navigator.push(
        context,
        DetailsScreen.route(product, heroTag: 'recent'),
      ),
      child: Container(
        width: 142,
        padding: const EdgeInsets.all(Sp.sm),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: Rad.card,
          border: Border.all(color: pal.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'recent-${product.id}',
              child: ProductImage(product, size: 76),
            ),
            const SizedBox(height: 8),
            Text(
              product.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              egp(product.price),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories();

  static const _shown = 8;

  @override
  Widget build(BuildContext context) {
    final cats = DrugCategory.list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Browse by category'.tr(),
          action: 'See all'.tr(),
          onAction: () => _showAll(context),
        ),
        const SizedBox(height: Sp.sm),
        Padding(
          padding: Sp.page,
          child: GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: Sp.md,
            crossAxisSpacing: Sp.sm,
            childAspectRatio: .82,
            children: [for (final c in cats.take(_shown)) CategoryTile(c)],
          ),
        ),
      ],
    );
  }

  void _showAll(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .85,
      ),
      builder: (_) => SafeArea(
        child: GridView.count(
          padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xl),
          crossAxisCount: 4,
          mainAxisSpacing: Sp.md,
          crossAxisSpacing: Sp.sm,
          childAspectRatio: .82,
          children: [
            for (final c in DrugCategory.list)
              CategoryTile(c, closeSheet: true),
          ],
        ),
      ),
    );
  }
}

class CategoryTile extends StatelessWidget {
  const CategoryTile(this.category, {super.key, this.closeSheet = false});
  final DrugCategory category;
  final bool closeSheet;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Pressable(
      haptic: true,
      onTap: () {
        if (closeSheet) Navigator.pop(context);
        Navigator.push(context, SearchScreen.route(category: category));
      },
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: pal.primarySoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(category.icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            category.title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
