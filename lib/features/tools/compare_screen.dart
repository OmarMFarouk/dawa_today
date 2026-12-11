import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/formatters.dart';
import '../../data/models/product.dart';
import '../../shared/illustrations/illustration_painter.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pill.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/product_image.dart';
import '../details/details_screen.dart';
import 'drug_picker.dart';

/// Side-by-side comparison of up to three drugs; the cheapest is highlighted.
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, this.initial = const []});
  final List<Product> initial;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  static const _max = 3;
  late final List<Product> _items = List.of(widget.initial);

  Future<void> _add() async {
    final p = await pickDrug(context, title: 'Add to comparison'.tr());
    if (p != null && mounted && !_items.contains(p))
      setState(() => _items.add(p));
  }

  @override
  Widget build(BuildContext context) {
    final cheapest = _items.length < 2
        ? null
        : _items.reduce((a, b) => a.price <= b.price ? a : b);
    return Scaffold(
      appBar: AppBar(title: Text('Compare drugs'.tr())),
      body: _items.isEmpty
          ? EmptyState(
              kind: IllustrationKind.search,
              title: 'Compare side by side'.tr(),
              message:
                  'Pick two or three drugs to see price, form and availability together.'
                      .tr(),
              actionLabel: 'Choose a drug'.tr(),
              onAction: _add,
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xxl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < _max; i++) ...[
                        if (i > 0) const SizedBox(width: Sp.sm),
                        Expanded(
                          child: i < _items.length
                              ? _Column(
                                  product: _items[i],
                                  best: _items[i] == cheapest,
                                  onRemove: () =>
                                      setState(() => _items.removeAt(i)),
                                )
                              : i == _items.length
                              ? _AddSlot(onTap: _add)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                  if (_items.length >= 2) ...[
                    const SizedBox(height: Sp.xl),
                    _Table(items: _items, cheapest: cheapest!),
                  ],
                ],
              ),
            ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.product,
    required this.best,
    required this.onRemove,
  });
  final Product product;
  final bool best;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Pressable(
      onTap: () => Navigator.push(context, DetailsScreen.route(product)),
      child: Container(
        padding: const EdgeInsets.all(Sp.sm),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: Rad.card,
          border: Border.all(
            color: best ? AppColors.green : pal.border,
            width: best ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: GestureDetector(
                onTap: onRemove,
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: pal.textMuted,
                ),
              ),
            ),
            ProductImage(product, size: 64),
            const SizedBox(height: Sp.sm),
            Text(
              product.displayName,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              egp(product.price),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            if (best)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Pill(
                  'Cheapest'.tr(),
                  color: const Color(0xFF0B7A55),
                  background: pal.successSoft,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddSlot extends StatelessWidget {
  const _AddSlot({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Pressable(
      onTap: onTap,
      haptic: true,
      child: Container(
        height: 190,
        decoration: BoxDecoration(
          color: pal.primarySoft,
          borderRadius: Rad.card,
          border: Border.all(color: AppColors.primary.withValues(alpha: .35)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: AppColors.primary, size: 30),
            SizedBox(height: 4),
            Text(
              'Add drug'.tr(),
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({required this.items, required this.cheapest});
  final List<Product> items;
  final Product cheapest;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final maxPrice = items.map((e) => e.price).reduce((a, b) => a > b ? a : b);
    final rows = <(String, String Function(Product))>[
      ('Form'.tr(), (p) => p.form ?? '—'),
      ('Company'.tr(), (p) => p.company ?? '—'),
      ('Active'.tr(), (p) => p.activeText.isEmpty ? '—' : p.activeText),
      ('Stock'.tr(), (p) => p.shortage ? 'Shortage'.tr() : 'Available'.tr()),
    ];
    return AppCard(
      padding: const EdgeInsets.all(Sp.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Price difference'.tr(), style: context.text.titleMedium),
          const SizedBox(height: Sp.md),
          for (final p in items) ...[
            Text(
              p.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: pal.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: maxPrice == 0 ? 0 : p.price / maxPrice),
                      duration: Dur.slow,
                      curve: Curves.easeOutCubic,
                      builder: (_, v, __) => LinearProgressIndicator(
                        value: v,
                        minHeight: 10,
                        backgroundColor: pal.surfaceAlt,
                        color: p == cheapest
                            ? AppColors.green
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 74,
                  child: Text(
                    egp(p.price),
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Sp.md),
          ],
          Text(
            'Choosing {} saves up to {}.'.tr(
              args: [cheapest.displayName, egp(maxPrice - cheapest.price)],
            ),
            style: const TextStyle(
              color: Color(0xFF0B7A55),
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
          const Divider(height: Sp.xl),
          for (final r in rows) ...[
            Text(
              r.$1,
              style: TextStyle(
                color: pal.textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: Sp.sm),
                  Expanded(
                    child: i < items.length
                        ? Text(
                            r.$2(items[i]),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              height: 1.3,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
            const SizedBox(height: Sp.lg),
          ],
        ],
      ),
    );
  }
}
