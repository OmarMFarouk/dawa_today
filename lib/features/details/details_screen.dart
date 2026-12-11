import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../app/di.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/formatters.dart';
import '../../data/models/product.dart';
import '../../shared/widgets/app_notice.dart';
import '../../shared/widgets/offline_banner.dart';
import '../../shared/widgets/pill.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/product_image.dart';
import '../../shared/widgets/product_tile.dart';
import '../../shared/widgets/shimmer.dart';
import '../library/library_cubit.dart';
import '../share/share_sheet.dart';
import '../tools/compare_screen.dart';
import '../viewer/image_viewer.dart';
import 'details_cubit.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.product, this.heroTag});
  final Product product;
  final String? heroTag;

  static Route<void> route(Product p, {String? heroTag}) => MaterialPageRoute(
    builder: (_) => DetailsScreen(product: p, heroTag: heroTag),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DetailsCubit>(param1: product)..load(),
      child: _DetailsView(product: product, heroTag: heroTag),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.product, this.heroTag});
  final Product product;
  final String? heroTag;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  final _scroll = ScrollController();
  final _altKey = GlobalKey();
  bool _titleVisible = false;

  Product get p => widget.product;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<LibraryCubit>().viewed(p),
    );
    _scroll.addListener(() {
      final v = _scroll.offset > 250;
      if (v != _titleVisible) setState(() => _titleVisible = v);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _jumpToAlternatives() => Scrollable.ensureVisible(
    _altKey.currentContext!,
    duration: Dur.slow,
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Scaffold(
      bottomNavigationBar: _ActionBar(
        product: p,
        onCheaper: _jumpToAlternatives,
      ),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 300,
            backgroundColor: pal.background,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leadingWidth: 64,
            leading: _RoundIcon(
              FontAwesomeIcons.arrowLeft,
              'Back'.tr(),
              () => Navigator.maybePop(context),
            ),
            title: AnimatedOpacity(
              opacity: _titleVisible ? 1 : 0,
              duration: Dur.fast,
              child: Text(
                p.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            actions: [
              _RoundIcon(
                FontAwesomeIcons.shareNodes,
                'Share'.tr(),
                () => showShareSheet(context, product: p),
              ),
              const SizedBox(width: Sp.md),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _Hero(product: p, heroTag: widget.heroTag),
            ),
          ),
          const SliverToBoxAdapter(child: OfflineBanner()),
          SliverToBoxAdapter(child: _Header(product: p)),
          SliverToBoxAdapter(child: _Info(product: p)),
          SliverToBoxAdapter(
            key: _altKey,
            child: _Alternatives(product: p),
          ),
          SliverToBoxAdapter(child: _Footer()),
        ],
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Center(
      child: Pressable(
        onTap: onTap,
        haptic: true,
        semanticLabel: label,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: pal.surface,
            shape: BoxShape.circle,
            border: Border.all(color: pal.border),
          ),
          child: Icon(icon, size: 16, color: pal.text),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.product, this.heroTag});
  final Product product;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    final img = ProductImage(product, size: 200, radius: 28, padding: 14);
    return Container(
      padding: EdgeInsets.only(top: top, bottom: Sp.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [pal.primarySoft, pal.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Pressable(
          semanticLabel: 'Open photo'.tr(),
          onTap: () => openImageViewer(context, [
            ViewerItem.product(
              product,
              heroTag: heroTag == null ? null : '$heroTag-${product.id}',
            ),
          ]),
          child: Stack(
            children: [
              heroTag == null
                  ? img
                  : Hero(tag: '$heroTag-${product.id}', child: img),
              PositionedDirectional(
                end: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .55),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    FontAwesomeIcons.expand,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (p.form?.isNotEmpty == true)
                Pill(
                  p.form!,
                  color: AppColors.primary,
                  background: pal.primarySoft,
                ),
              if (p.category?.isNotEmpty == true)
                Pill(
                  titleCase(p.category!),
                  color: pal.textSecondary,
                  background: pal.surfaceAlt,
                ),
              p.shortage
                  ? const ShortagePill()
                  : Pill(
                      'Available'.tr(),
                      color: const Color(0xFF0B7A55),
                      background: pal.successSoft,
                      icon: FontAwesomeIcons.check,
                    ),
            ],
          ),
          const SizedBox(height: Sp.md),
          Text(
            p.displayName,
            style: context.text.headlineMedium?.copyWith(
              fontSize: 26,
              height: 1.15,
            ),
          ),
          if (p.arabicName != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                p.arabicName!,
                style: TextStyle(fontSize: 17, color: pal.textSecondary),
              ),
            ),
          if (p.company?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    FontAwesomeIcons.industry,
                    size: 12,
                    color: pal.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      p.company!,
                      style: TextStyle(
                        fontSize: 14,
                        color: pal.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Sp.lg),
          _PriceCard(product: p),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return Container(
      padding: const EdgeInsets.all(Sp.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.primaryGradient,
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
                  'Public price'.tr(),
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  egp(p.price),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -.6,
                  ),
                ),
              ],
            ),
          ),
          if (p.hasPriceChange) _Change(product: p),
        ],
      ),
    );
  }
}

class _Change extends StatelessWidget {
  const _Change({required this.product});
  final Product product;
  @override
  Widget build(BuildContext context) {
    final up = product.priceChangePct > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                up
                    ? FontAwesomeIcons.arrowTrendUp
                    : FontAwesomeIcons.arrowTrendDown,
                color: Colors.white,
                size: 13,
              ),
              const SizedBox(width: 6),
              Text(
                '${product.priceChangePct.abs().toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          Text(
            'was {}'.tr(args: [egp(product.oldPrice)]),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ),
    );
  }
}

/// Docked primary actions: save, compare and the main "find cheaper" call.
class _ActionBar extends StatelessWidget {
  const _ActionBar({required this.product, required this.onCheaper});
  final Product product;
  final VoidCallback onCheaper;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Container(
      decoration: BoxDecoration(
        color: pal.surface,
        border: Border(top: BorderSide(color: pal.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.md, Sp.lg, Sp.md),
          child: Row(
            children: [
              _BarButton(
                icon: FontAwesomeIcons.scaleBalanced,
                label: 'Compare'.tr(),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => CompareScreen(initial: [product]),
                  ),
                ),
              ),
              const SizedBox(width: Sp.sm),
              _SaveButton(product),
              const SizedBox(width: Sp.md),
              Expanded(
                child: Pressable(
                  haptic: true,
                  onTap: onCheaper,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          FontAwesomeIcons.piggyBank,
                          size: 16,
                          color: Colors.white,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Find cheaper'.tr(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Pressable(
      haptic: true,
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: pal.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 18, color: pal.text),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton(this.product);
  final Product product;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<LibraryCubit, bool>(
      (c) => c.state.isFavorite(product.id),
    );
    final pal = context.pal;
    return Pressable(
      haptic: true,
      semanticLabel: saved ? 'Remove from saved'.tr() : 'Save drug'.tr(),
      onTap: () {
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
      child: AnimatedContainer(
        duration: Dur.base,
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: saved ? pal.dangerSoft : pal.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedSwitcher(
          duration: Dur.base,
          transitionBuilder: (c, a) => ScaleTransition(
            scale: CurvedAnimation(parent: a, curve: Curves.easeOutBack),
            child: c,
          ),
          child: Icon(
            saved ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart,
            key: ValueKey(saved),
            size: 18,
            color: saved ? AppColors.red : pal.text,
          ),
        ),
      ),
    );
  }
}

/// Titled card used for every content block so the page reads as one system.
class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
  });
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Sp.lg),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(Rad.lg),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: pal.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 14, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(title, style: context.text.titleMedium),
            ],
          ),
          const SizedBox(height: Sp.md),
          child,
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final pal = context.pal;
    final actives =
        p.active
            ?.split('+')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    final sections = <Widget>[
      if (actives.isNotEmpty)
        _Section(
          icon: FontAwesomeIcons.flask,
          title: 'Active ingredient'.tr(),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in actives)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: pal.surfaceAlt,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    a,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
            ],
          ),
        ),
      if (p.usesText.isNotEmpty)
        _Section(
          icon: FontAwesomeIcons.stethoscope,
          title: 'Used for'.tr(),
          child: _Collapsible(text: p.usesText),
        ),
      if (p.descText.isNotEmpty)
        _Section(
          icon: FontAwesomeIcons.circleInfo,
          title: 'About this drug'.tr(),
          child: _Collapsible(text: p.descText),
        ),
      _Facts(product: p),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.lg, Sp.lg, 0),
      child: Column(
        children: [
          for (final w in sections) ...[w, const SizedBox(height: Sp.md)],
        ],
      ),
    );
  }
}

class _Collapsible extends StatefulWidget {
  const _Collapsible({required this.text});
  final String text;
  @override
  State<_Collapsible> createState() => _CollapsibleState();
}

class _CollapsibleState extends State<_Collapsible> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final long = widget.text.length > 180;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: Dur.base,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Text(
            widget.text,
            maxLines: _open || !long ? null : 4,
            overflow: _open || !long ? TextOverflow.visible : TextOverflow.fade,
            style: TextStyle(
              color: pal.textSecondary,
              height: 1.55,
              fontSize: 14.5,
            ),
          ),
        ),
        if (long)
          GestureDetector(
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _open ? 'Show less'.tr() : 'Read more'.tr(),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final updated = DateTime.tryParse(p.dateModified ?? '');
    final rows = <(IconData, String, String, bool)>[
      if (p.code?.isNotEmpty == true)
        (FontAwesomeIcons.barcode, 'Barcode'.tr(), p.code!, true),
      if (p.form?.isNotEmpty == true)
        (FontAwesomeIcons.pills, 'Form'.tr(), p.form!, false),
      if (p.company?.isNotEmpty == true)
        (FontAwesomeIcons.industry, 'Company'.tr(), p.company!, false),
      if (updated != null)
        (
          FontAwesomeIcons.clockRotateLeft,
          'Price updated'.tr(),
          timeAgo(updated),
          false,
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return _Section(
      icon: FontAwesomeIcons.list,
      title: 'Product info'.tr(),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i += 2) ...[
            if (i > 0) const SizedBox(height: Sp.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _Fact(rows[i])),
                const SizedBox(width: Sp.sm),
                Expanded(
                  child: i + 1 < rows.length
                      ? _Fact(rows[i + 1])
                      : const SizedBox(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.row);
  final (IconData, String, String, bool) row;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final copy = row.$4;
    return Pressable(
      onTap: copy
          ? () {
              Clipboard.setData(ClipboardData(text: row.$3));
              showNotice(context, 'Barcode copied'.tr());
            }
          : null,
      child: Container(
        padding: const EdgeInsets.all(Sp.md),
        decoration: BoxDecoration(
          color: pal.surfaceAlt,
          borderRadius: Rad.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(row.$1, size: 12, color: pal.textMuted),
                const SizedBox(width: 6),
                Text(
                  row.$2,
                  style: TextStyle(
                    color: pal.textMuted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                if (copy) ...[
                  const Spacer(),
                  const Icon(
                    FontAwesomeIcons.copy,
                    size: 11,
                    color: AppColors.primary,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              row.$3,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _Alternatives extends StatelessWidget {
  const _Alternatives({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.only(top: Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.md),
            child: Row(
              children: [
                const Icon(
                  FontAwesomeIcons.piggyBank,
                  size: 15,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Text(
                  'Cheaper alternatives'.tr(),
                  style: context.text.titleMedium,
                ),
                const Spacer(),
                Text(
                  'Cheapest first'.tr(),
                  style: TextStyle(color: pal.textMuted, fontSize: 12.5),
                ),
              ],
            ),
          ),
          BlocBuilder<DetailsCubit, DetailsState>(
            builder: (context, s) {
              if (s.loading && s.alternatives.isEmpty) {
                return const Shimmer(
                  child: Padding(
                    padding: Sp.page,
                    child: Column(
                      children: [
                        ProductTileSkeleton(),
                        SizedBox(height: Sp.md),
                        ProductTileSkeleton(),
                      ],
                    ),
                  ),
                );
              }
              if (s.alternatives.isEmpty) {
                return Padding(
                  padding: Sp.page,
                  child: Text(
                    s.failed
                        ? (s.offline
                              ? 'Connect to the internet to see alternatives.'
                                    .tr()
                              : 'Could not load alternatives.'.tr())
                        : 'No alternatives found.'.tr(),
                    style: TextStyle(color: pal.textSecondary),
                  ),
                );
              }
              return Column(
                children: [
                  for (final a in s.alternatives)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Sp.lg,
                        0,
                        Sp.lg,
                        Sp.md,
                      ),
                      child: ProductTile(
                        product: a.product,
                        heroScope: 'alt',
                        highlight: null,
                        onTap: () => Navigator.push(
                          context,
                          DetailsScreen.route(a.product, heroTag: 'alt'),
                        ),
                        onImageTap: () => openImageViewer(context, [
                          ViewerItem.product(
                            a.product,
                            heroTag: 'alt-${a.product.id}',
                          ),
                        ]),
                        badge: a.savings > 0.5 ? _Saving(a.savings) : null,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Saving extends StatelessWidget {
  const _Saving(this.amount);
  final double amount;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 4),
    child: Pill(
      'Save {}'.tr(args: [amount.toStringAsFixed(0)]),
      color: const Color(0xFF0B7A55),
      background: context.pal.successSoft,
    ),
  );
}

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.xl, Sp.xl, Sp.xl, Sp.xl),
      child: Text(
        'For information only. Prices follow official listings and may differ at the pharmacy. Ask your doctor or pharmacist before changing any medicine.'
            .tr(),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: context.pal.textMuted,
          fontSize: 12,
          height: 1.5,
        ),
      ),
    );
  }
}
