import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../data/models/product.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_notice.dart';
import 'share_card.dart';
import 'share_text.dart';

/// Share a single drug or a list, as an image card or as plain text.
Future<void> showShareSheet(
  BuildContext context, {
  Product? product,
  List<Product>? products,
  String? listTitle,
}) {
  assert((product == null) != (products == null));
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _ShareSheet(
      product: product,
      products: products,
      listTitle: listTitle ?? 'My medicines'.tr(),
    ),
  );
}

class _ShareSheet extends StatefulWidget {
  const _ShareSheet({this.product, this.products, required this.listTitle});
  final Product? product;
  final List<Product>? products;
  final String listTitle;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  final _key = GlobalKey();
  bool _busy = false;

  String get _text => widget.product != null
      ? productShareText(widget.product!)
      : listShareText(widget.listTitle, widget.products!);

  Future<void> _shareImage() async {
    setState(() => _busy = true);
    try {
      final boundary =
          _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/dawa_today_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Dawa Today · Powered by barmajha.com'.tr(),
        ),
      );
    } catch (_) {
      if (mounted)
        showNotice(context, 'Could not create the image'.tr(), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Share'.tr(), style: context.text.titleLarge),
            const SizedBox(height: Sp.md),
            Container(
              padding: const EdgeInsets.all(Sp.md),
              decoration: BoxDecoration(
                color: pal.surfaceAlt,
                borderRadius: BorderRadius.circular(Rad.lg),
              ),
              child: FittedBox(
                child: RepaintBoundary(
                  key: _key,
                  child: widget.product != null
                      ? DrugShareCard(widget.product!)
                      : ListShareCard(
                          title: widget.listTitle,
                          items: widget.products!,
                        ),
                ),
              ),
            ),
            const SizedBox(height: Sp.lg),
            AppButton(
              label: 'Share as image'.tr(),
              icon: Icons.image_outlined,
              loading: _busy,
              onPressed: _shareImage,
            ),
            const SizedBox(height: Sp.sm),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Share text'.tr(),
                    icon: Icons.ios_share_rounded,
                    kind: ButtonKind.tonal,
                    onPressed: () =>
                        SharePlus.instance.share(ShareParams(text: _text)),
                  ),
                ),
                const SizedBox(width: Sp.sm),
                Expanded(
                  child: AppButton(
                    label: 'Copy'.tr(),
                    icon: Icons.copy_rounded,
                    kind: ButtonKind.tonal,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _text));
                      if (context.mounted) {
                        Navigator.pop(context);
                        showNotice(context, 'Copied to clipboard'.tr());
                      }
                    },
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
