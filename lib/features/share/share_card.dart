import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/util/formatters.dart';
import '../../data/models/product.dart';

const _ink = Color(0xFF1A1A2E);
const _muted = Color(0xFF6B7280);
const _line = Color(0xFFE5E9F0);

/// Fixed-size branded card, rendered to an image for sharing. Colours are
/// explicit (not themed) so the picture looks the same in light and dark.
class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: AppColors.brandGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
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
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          child,
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: _line)),
            ),
            alignment: Alignment.center,
            child: Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 12,
                  color: _muted,
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(text: 'Powered by '.tr()),
                  TextSpan(
                    text: 'barmajha.com',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DrugShareCard extends StatelessWidget {
  const DrugShareCard(this.product, {super.key});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    return _CardFrame(
      title: 'Dawa Today'.tr(),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _line),
                  ),
                  child: p.imageUrl == null
                      ? const SizedBox()
                      : CachedNetworkImage(
                          imageUrl: p.imageUrl!,
                          fit: BoxFit.contain,
                          errorWidget: (_, __, ___) => const SizedBox(),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.displayName,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      if (p.arabicName != null)
                        Text(
                          p.arabicName!,
                          style: const TextStyle(color: _muted, fontSize: 14),
                        ),
                      if (p.company?.isNotEmpty == true)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            p.company!,
                            style: const TextStyle(color: _muted, fontSize: 13),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  egp(p.price),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5,
                  ),
                ),
                const SizedBox(width: 10),
                if (p.hasPriceChange)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      egp(p.oldPrice),
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 14,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
              ],
            ),
            if (p.activeText.isNotEmpty || p.form?.isNotEmpty == true) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (p.form?.isNotEmpty == true) _Chip(p.form!),
                  if (p.activeText.isNotEmpty) _Chip(p.activeText),
                  if (p.shortage) _Chip('Shortage'.tr(), warn: true),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ListShareCard extends StatelessWidget {
  const ListShareCard({super.key, required this.title, required this.items});
  final String title;
  final List<Product> items;

  static const _maxRows = 8;

  @override
  Widget build(BuildContext context) {
    final shown = items.take(_maxRows).toList();
    final total = items.fold<double>(0, (s, p) => s + p.price);
    return _CardFrame(
      title: 'Dawa Today'.tr(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: _ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            for (final p in shown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      egp(p.price),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            if (items.length > _maxRows)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '+ ${items.length - _maxRows} more',
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE6F1FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Text(
                    'Total'.tr(),
                    style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    egp(total),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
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
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, {this.warn = false});
  final String text;
  final bool warn;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: warn ? const Color(0xFFFEF1D6) : const Color(0xFFF1F4F8),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: warn ? const Color(0xFFB45309) : const Color(0xFF3B4254),
      ),
    ),
  );
}
