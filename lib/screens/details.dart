import 'package:cached_network_image/cached_network_image.dart';
import 'package:dawa_today/blocs/products_bloc/products_cubit.dart';
import 'package:dawa_today/blocs/products_bloc/products_states.dart';
import 'package:dawa_today/components/general/image_dialog.dart';
import 'package:dawa_today/components/general/snackbar.dart';
import 'package:dawa_today/enums/forms.dart';
import 'package:dawa_today/models/drug_model.dart';
import 'package:dawa_today/services/time_handler.dart';
import 'package:dawa_today/src/app_colors.dart';
import 'package:dawa_today/src/app_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../components/general/share_sheet.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Entry screen
// ─────────────────────────────────────────────────────────────────────────────

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.fromApi,
  });

  final Product? product;
  final bool fromApi;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    BlocProvider.of<ProductsCubit>(context).alternativesList.clear();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProductsCubit, ProductsStates>(
      listener: (context, state) {
        if (state is ProductsFailure) {
          MySnackBar.show(context: context, isAlert: true, text: state.msg);
        } else if (state is ProductsSuccess) {
          MySnackBar.show(context: context, isAlert: false, text: state.msg);
        }
      },
      builder: (context, state) => SafeArea(
        child: Scaffold(
          backgroundColor: AppColors.backGround,
          extendBodyBehindAppBar: true,
          body: widget.product == null
              ? const Center(child: Text('Product not found'))
              : _ProductDetailsBody(product: widget.product!),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Body
// ─────────────────────────────────────────────────────────────────────────────

class _ProductDetailsBody extends StatefulWidget {
  const _ProductDetailsBody({required this.product});
  final Product product;

  @override
  State<_ProductDetailsBody> createState() => _ProductDetailsBodyState();
}

class _ProductDetailsBodyState extends State<_ProductDetailsBody> {
  bool _showAlternatives = false;

  Product get product => widget.product;

  void _toggleFavorite() {
    context.read<ProductsCubit>().manageFavorites(product);
    setState(() {});
  }

  void _shareProduct() => ShareSheet.show(context, product: product);

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;

    return Stack(
      children: [
        SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: top + 70),
              _HeroImage(product: product),
              const SizedBox(height: 12),
              _TagRow(product: product),
              _NameSection(product: product),
              const SizedBox(height: 14),
              _PriceSection(product: product),
              const SizedBox(height: 16),
              const _Divider(),
              _AlternativesSection(
                product: product,
                show: _showAlternatives,
                onToggle: () {
                  if (!_showAlternatives) {
                    context.read<ProductsCubit>().fetchByAlts(
                      product.category!,
                    );
                  }
                  setState(() => _showAlternatives = !_showAlternatives);
                },
              ),
              const SizedBox(height: 16),
              const _Divider(),
              if (product.activeC.isNotEmpty)
                _CollapsibleInfoSection(
                  icon: Icons.extension_outlined,
                  title: 'ACTIVE ELEMENT',
                  content: product.activeC,
                  chip: false,
                ),
              if (product.usesC.isNotEmpty)
                _CollapsibleInfoSection(
                  icon: Icons.medical_services_outlined,
                  title: 'MEDICAL USES',
                  content: product.usesC,
                  chip: true,
                ),
              if (product.descC.isNotEmpty)
                _CollapsibleInfoSection(
                  icon: Icons.label_outline_rounded,
                  title: 'DESCRIPTION',
                  content: product.descC,
                  chip: false,
                ),
              _MetaSection(product: product),
              const SizedBox(height: 20),
              _BottomActions(
                product: product,
                onFavorite: _toggleFavorite,
                onViewAlts: () => setState(() => _showAlternatives = true),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
        _FloatingAppBar(
          product: product,
          onBack: () => AppNavigator.pop(context),
          onFavorite: _toggleFavorite,
          onShare: _shareProduct,
        ),
        Positioned(
          top: top + 56,
          left: 0,
          right: 0,
          child: Container(height: 1, color: AppColors.divider),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Floating AppBar
// ─────────────────────────────────────────────────────────────────────────────

class _FloatingAppBar extends StatelessWidget {
  const _FloatingAppBar({
    required this.product,
    required this.onBack,
    required this.onFavorite,
    required this.onShare,
  });

  final Product product;
  final VoidCallback onBack;
  final VoidCallback onFavorite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
              const Expanded(
                child: Text(
                  'Drug Specifications',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                onPressed: onFavorite,
                icon: Icon(
                  product.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border_rounded,
                  color: product.isFavorite
                      ? AppColors.red
                      : AppColors.textMuted,
                  size: 20,
                ),
              ),
              IconButton(
                onPressed: onShare,
                icon: const Icon(
                  Icons.share_outlined,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero image
// ─────────────────────────────────────────────────────────────────────────────

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: () {
          if (product.image?.isNotEmpty == true) {
            ImageDialog.show(context, product.image);
          }
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Container(
                height: 210,
                width: double.infinity,
                color: AppColors.chipBg,
                child: product.image?.isNotEmpty == true
                    ? CachedNetworkImage(
                        imageUrl: product.image!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => _PillsPlaceholder(),
                      )
                    : _PillsPlaceholder(),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: _AvailabilityBadge(hasShortage: product.hasShortage),
              ),
              if (product.code?.isNotEmpty == true)
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: _CodeBadge(code: product.code!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillsPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(FontAwesomeIcons.pills, size: 48, color: AppColors.textMuted),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.hasShortage});
  final bool hasShortage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: hasShortage ? AppColors.orange : AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Icon(
            hasShortage
                ? Icons.warning_amber_rounded
                : Icons.check_circle_rounded,
            color: Colors.white,
            size: 13,
          ),
          Text(
            hasShortage ? 'Market Shortage' : 'Highly Available',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CodeBadge extends StatelessWidget {
  const _CodeBadge({required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        code,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tag row
// ─────────────────────────────────────────────────────────────────────────────

class _TagRow extends StatelessWidget {
  const _TagRow({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Wrap(
        spacing: 8,
        children: [
          if (product.category != null && product.category!.isNotEmpty)
            _Chip(product.category!, AppColors.primary),
          if (product.form != null && product.form!.isNotEmpty)
            _Chip(DrugFormsEnum.getEn(product.form!), AppColors.textSecondary),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Name + company
// ─────────────────────────────────────────────────────────────────────────────

class _NameSection extends StatelessWidget {
  const _NameSection({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            product.name?.split('||').first ?? '',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          if (product.company != null) ...[
            const SizedBox(height: 4),
            Row(
              spacing: 6,
              children: [
                const Icon(
                  Icons.business_outlined,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                Expanded(
                  child: SelectableText(
                    product.company!,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      overflow: TextOverflow.ellipsis,
                    ),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Price section
// ─────────────────────────────────────────────────────────────────────────────

class _PriceSection extends StatelessWidget {
  const _PriceSection({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _PriceColumn(
            label: 'Official Public Price',
            amount: '${product.price?.toStringAsFixed(1)} EGP',
            color: AppColors.primary,
            strikeThrough: false,
          ),
          if (product.hasOldPrice)
            _PriceColumn(
              label: 'Most Recent Price',
              amount: '${product.oldPrice?.toStringAsFixed(1)} EGP',
              color: AppColors.orange,
              strikeThrough: true,
            ),
        ],
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  const _PriceColumn({
    required this.label,
    required this.amount,
    required this.color,
    required this.strikeThrough,
  });

  final String label;
  final String amount;
  final Color color;
  final bool strikeThrough;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        SelectableText(
          amount,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            decoration: strikeThrough ? TextDecoration.lineThrough : null,
            decorationThickness: 0.5,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Collapsible info section
// Uses LayoutBuilder + TextPainter fully inside the stateful widget so
// overflow detection is synchronous — no cross-widget callbacks needed.
// ─────────────────────────────────────────────────────────────────────────────

class _CollapsibleInfoSection extends StatefulWidget {
  const _CollapsibleInfoSection({
    required this.icon,
    required this.title,
    required this.content,
    required this.chip,
  });

  final IconData icon;
  final String title;
  final String content;
  final bool chip;

  @override
  State<_CollapsibleInfoSection> createState() =>
      _CollapsibleInfoSectionState();
}

class _CollapsibleInfoSectionState extends State<_CollapsibleInfoSection> {
  static const _kMaxLines = 3;
  static const _kTextStyle = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12,
    height: 1.5,
  );

  bool _expanded = false;

  bool _doesOverflow(String text, double width) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: _kTextStyle),
      maxLines: _kMaxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
    return tp.didExceedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ──────────────────────────────────────────────────────
          Row(
            spacing: 6,
            children: [
              Icon(widget.icon, color: AppColors.primary, size: 15),
              Text(
                widget.title,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: widget.content));
                  Fluttertoast.showToast(
                    msg: 'Copied',
                    fontAsset:
                        'assets/fonts/cairo/Cairo-VariableFont_slnt,wght.ttf',
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.copy, color: AppColors.primary, size: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Body ─────────────────────────────────────────────────────────
          widget.chip
              ? _ChipContent(label: widget.content)
              : Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.chipBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final overflows = _doesOverflow(
                        widget.content,
                        constraints.maxWidth,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.content,
                            maxLines: _expanded ? null : _kMaxLines,
                            style: _kTextStyle,
                          ),
                          if (overflows || _expanded) ...[
                            const SizedBox(height: 6),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _expanded = !_expanded),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 4,
                                children: [
                                  Text(
                                    _expanded ? 'Show less' : 'Read more',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Icon(
                                    _expanded
                                        ? Icons.keyboard_arrow_up_rounded
                                        : Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.primary,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}

class _ChipContent extends StatelessWidget {
  const _ChipContent({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: SelectableText(
        label,
        style: const TextStyle(color: AppColors.primary, fontSize: 12),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Alternatives section
// ─────────────────────────────────────────────────────────────────────────────

class _AlternativesSection extends StatelessWidget {
  const _AlternativesSection({
    required this.product,
    required this.show,
    required this.onToggle,
  });

  final Product product;
  final bool show;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _IconBox(icon: Icons.sync_rounded),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Bio-Equivalent Alternatives',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (cubit.alternativesList.isNotEmpty)
                        _CountBadge(count: cubit.alternativesList.length),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Discover certified domestic equivalents with identical therapeutic effects and optimized cost.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onToggle,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      icon: Icon(
                        show
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        show
                            ? 'Hide Alternatives List'
                            : 'View Alternatives List',
                        style: const TextStyle(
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
            if (show) ...[
              const Divider(height: 1),
              BlocBuilder<ProductsCubit, ProductsStates>(
                builder: (context, state) {
                  final list = cubit.alternativesList;
                  if (state is ProductsLoading && list.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  }
                  if (list.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No alternatives found.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, indent: 60),
                    itemBuilder: (_, i) =>
                        _AlternativeTile(alt: list[i]!, original: product),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlternativeTile extends StatelessWidget {
  const _AlternativeTile({required this.alt, required this.original});

  final Product alt;
  final Product original;

  @override
  Widget build(BuildContext context) {
    final saving = (original.price ?? 0) - (alt.price ?? 0);

    return GestureDetector(
      onTap: () => AppNavigator.push(
        context,
        ProductDetailsScreen(product: alt, fromApi: true),
        NavigatorAnimation.fadeSlideAnimation,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            _ProductThumbnail(imageUrl: alt.image),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Flexible(
                        child: Text(
                          alt.name?.split('||').first ?? '',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                  if (alt.company != null)
                    Row(
                      spacing: 3,
                      children: [
                        Expanded(
                          child: Text(
                            alt.company!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              overflow: TextOverflow.ellipsis,
                            ),
                            maxLines: 1,
                          ),
                        ),
                        _ReadyBadge(),
                      ],
                    ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 3,
              children: [
                Text(
                  '${alt.price?.toStringAsFixed(0)} EGP',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                if (saving > 0.5)
                  Text(
                    'Save ${saving.toStringAsFixed(0)} EGP',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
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

// ─────────────────────────────────────────────────────────────────────────────
// Meta section
// ─────────────────────────────────────────────────────────────────────────────

class _MetaSection extends StatelessWidget {
  const _MetaSection({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          if (product.id != null)
            _MetaRow('Arabic Name', '${product.nameAr}', icon: Icons.badge),
          if (product.code?.isNotEmpty == true)
            _MetaRow('Bar Code', product.code!, icon: Icons.qr_code),
          if (product.dateCreated?.isNotEmpty == true)
            _MetaRow(
              'Date Created',
              TimeHandler(date: product.dateCreated!).shortFormat,
              icon: Icons.calendar_today_outlined,
            ),
          if (product.dateModified?.isNotEmpty == true)
            _MetaRow(
              'Date Modified',
              TimeHandler(date: product.dateModified!).shortFormat,
              icon: Icons.calendar_today_outlined,
            ),
          const SizedBox(height: 8),
          const Text(
            'Pricing adheres to the official Egyptian Drug Authority guidelines.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bottom actions
// ─────────────────────────────────────────────────────────────────────────────

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.product,
    required this.onFavorite,
    required this.onViewAlts,
  });

  final Product product;
  final VoidCallback onFavorite;
  final VoidCallback onViewAlts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onFavorite,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: product.isFavorite ? AppColors.primary : AppColors.red,
                ),
                foregroundColor: product.isFavorite
                    ? AppColors.primary
                    : AppColors.red,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: Icon(
                product.isFavorite
                    ? Icons.favorite
                    : Icons.favorite_border_rounded,
                size: 16,
              ),
              label: Text(
                product.isFavorite ? 'Saved' : 'Save to Favorites',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          Expanded(
            child: ElevatedButton(
              onPressed: onViewAlts,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'View Alternatives',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared micro-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(indent: 16, endIndent: 16);
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        label.split(' ')[0].split('.').take(2).join(' • '),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow(this.label, this.value, {this.icon});
  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              SelectableText(
                value,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              if (icon != null)
                Icon(icon, size: 13, color: AppColors.textMuted),
            ],
          ),
        ],
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: AppColors.primary, size: 18),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _ReadyBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Ready',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({this.imageUrl});
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 48,
        height: 48,
        color: AppColors.chipBg,
        child: imageUrl?.isNotEmpty == true
            ? CachedNetworkImage(
                imageUrl: imageUrl!,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const Icon(
                  FontAwesomeIcons.pills,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              )
            : const Icon(
                FontAwesomeIcons.pills,
                size: 20,
                color: AppColors.textMuted,
              ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ProductShareSheet
// Builds a formatted drug summary and shows a bottom sheet with three
// actions: native OS share, copy to clipboard, WhatsApp deep-link.
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// Sheet UI
// ─────────────────────────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────────────────────────
// Share option button
// ─────────────────────────────────────────────────────────────────────────────
