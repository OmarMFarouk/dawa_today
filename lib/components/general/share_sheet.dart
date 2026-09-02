import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/drug_model.dart';
import '../../src/app_colors.dart';

class ShareSheet {
  ShareSheet._();

  /// Pass either [product] (single) or [products] (list). Not both.
  static void show(
    BuildContext context, {
    Product? product,
    List<Product>? products,
  }) {
    assert(
      product != null || (products != null && products.isNotEmpty),
      'Provide either product or products',
    );

    final isList = products != null && products.isNotEmpty;
    final text = isList
        ? _buildListShareText(products)
        : _buildSingleShareText(product!);
    final title = isList
        ? 'Saved Medications (${products.length})'
        : product!.name?.split('||').first ?? 'Drug';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ShareSheet(
        title: title,
        shareText: text,
        isList: isList,
        itemCount: isList ? products.length : 1,
      ),
    );
  }

  // ── Single product — rich detail ──────────────────────────────────────────

  static String _buildSingleShareText(Product product) {
    final name = product.name?.split('||').first ?? 'Unknown';
    final buf = StringBuffer();

    buf.writeln(name);
    if (product.company != null && product.company!.isNotEmpty) {
      buf.writeln('Company:${product.company}');
    }
    buf.writeln('Price: ${product.price?.toStringAsFixed(2)} EGP');
    if (product.category != null && product.category!.isNotEmpty) {
      buf.writeln('Category:${product.category}');
    }
    if (product.hasOldPrice) {
      buf.writeln(
        'Previous price: ${product.oldPrice?.toStringAsFixed(2)} EGP',
      );
    }
    buf.writeln(
      product.hasShortage
          ? 'Currently has a market shortage'
          : 'Highly available in pharmacies',
    );

    if (product.activeC.isNotEmpty) {
      buf.writeln();
      buf.writeln('Active element: ${product.activeC}');
    }
    if (product.usesC.isNotEmpty) {
      buf.writeln();
      buf.writeln('Medical uses: ${product.usesC}');
    }
    if (product.code?.isNotEmpty == true) {
      buf.writeln();
      buf.writeln('Barcode: ${product.code}');
    }

    buf.writeln();
    buf.write('Pricing per official EDA guidelines.');
    buf.writeln('───────────────────────');
    buf.writeln('Dawa Today App');
    return buf.toString().trim();
  }

  // ── Multiple products — name + price only ─────────────────────────────────

  static String _buildListShareText(List<Product> products) {
    final buf = StringBuffer();

    buf.writeln('Medication List (${products.length} items)');
    buf.writeln('───────────────────────');

    double total = 0;
    for (final p in products) {
      final name = p.name?.split('||').first ?? 'Unknown';
      final price = p.price ?? 0;
      total += price;
      buf.writeln('${name.padRight(30)} ${price.toStringAsFixed(2)} EGP');
    }

    buf.writeln('───────────────────────');
    buf.writeln('Estimated total: ${total.toStringAsFixed(2)} EGP');
    buf.writeln();
    buf.write('Pricing per official EDA guidelines.');
    buf.writeln('───────────────────────');
    buf.writeln('Dawa Today App');
    return buf.toString().trim();
  }
}

// ── Bottom sheet UI ───────────────────────────────────────────────────────────

class _ShareSheet extends StatelessWidget {
  const _ShareSheet({
    required this.title,
    required this.shareText,
    required this.isList,
    required this.itemCount,
  });

  final String title;
  final String shareText;
  final bool isList;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isList ? Icons.list_alt_rounded : Icons.share_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isList ? 'Share Medication List' : 'Share Drug Info',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),
          const Divider(indent: 20, endIndent: 20),
          const SizedBox(height: 4),

          // Preview
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.chipBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.divider),
              ),
              child: Text(
                shareText,
                maxLines: isList ? 8 : 5,
                overflow: TextOverflow.fade,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: _ShareOption(
                    icon: Icons.share_rounded,
                    label: 'Share',
                    color: AppColors.primary,
                    onTap: () {
                      Navigator.pop(context);
                      Share.share(
                        shareText,
                        subject: isList ? 'My Medication List' : title,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ShareOption(
                    icon: Icons.copy_rounded,
                    label: 'Copy',
                    color: AppColors.textSecondary,
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: shareText));
                      if (context.mounted) Navigator.pop(context);
                      Fluttertoast.showToast(
                        msg: 'Copied to clipboard',
                        fontAsset:
                            'assets/fonts/cairo/Cairo-VariableFont_slnt,wght.ttf',
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

class _ShareOption extends StatelessWidget {
  const _ShareOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
