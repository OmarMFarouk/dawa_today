import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/util/formatters.dart';
import '../../core/util/haptics.dart';
import '../../data/models/product.dart';
import '../../shared/widgets/app_notice.dart';
import '../../shared/widgets/drug_glyph.dart';
import '../../shared/widgets/favorite_button.dart';
import '../details/details_screen.dart';

/// One page of the viewer: a network image, a local file, or a drug photo.
class ViewerItem {
  const ViewerItem({
    this.url,
    this.file,
    required this.title,
    this.subtitle,
    this.product,
    this.heroTag,
  });
  final String? url;
  final String? file;
  final String title;
  final String? subtitle;
  final Product? product;
  final String? heroTag;

  factory ViewerItem.product(Product p, {String? heroTag}) => ViewerItem(
    url: p.imageUrl,
    title: p.displayName,
    subtitle: egp(p.price),
    product: p,
    heroTag: heroTag,
  );
}

Future<void> openImageViewer(
  BuildContext context,
  List<ViewerItem> items, {
  int index = 0,
}) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, __, ___) =>
          ImageViewerPage(items: items, initialIndex: index),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

/// Full-screen previewer: swipe between photos, pinch or double-tap to zoom,
/// drag down to dismiss, tap to hide the chrome, share, save and open details.
class ImageViewerPage extends StatefulWidget {
  const ImageViewerPage({
    super.key,
    required this.items,
    this.initialIndex = 0,
  });
  final List<ViewerItem> items;
  final int initialIndex;

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;
  bool _chrome = true;
  bool _zoomed = false;
  double _dy = 0;
  int _pointers = 0;

  ViewerItem get _item => widget.items[_index];

  double get _dragProgress => (_dy.abs() / 300).clamp(0.0, 1.0);

  Future<void> _share() async {
    try {
      final XFile file;
      if (_item.file != null) {
        file = XFile(_item.file!);
      } else if (_item.url != null) {
        file = XFile(
          (await DefaultCacheManager().getSingleFile(_item.url!)).path,
        );
      } else {
        return;
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [file],
          text:
              '${_item.title}${_item.subtitle != null ? ' · ${_item.subtitle}' : ''}\nDawa Today · Powered by barmajha.com',
        ),
      );
    } catch (_) {
      if (mounted)
        showNotice(context, 'Could not share this image'.tr(), isError: true);
    }
  }

  void _openDetails(Product p) {
    Navigator.of(context)
      ..pop()
      ..push(
        MaterialPageRoute<void>(
          builder: (_) => DetailsScreen(product: p, heroTag: 'viewer'),
        ),
      );
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = Colors.black.withValues(alpha: 1 - _dragProgress * .85);
    return Scaffold(
      backgroundColor: bg,
      body: Listener(
        onPointerDown: (_) => _pointers++,
        onPointerUp: (_) {
          _pointers = (_pointers - 1).clamp(0, 9);
          if (_pointers == 0 && _dy != 0) {
            if (_dy.abs() > 110) {
              Navigator.pop(context);
            } else {
              setState(() => _dy = 0);
            }
          }
        },
        onPointerCancel: (_) {
          _pointers = (_pointers - 1).clamp(0, 9);
          if (_dy != 0) setState(() => _dy = 0);
        },
        onPointerMove: (e) {
          if (_zoomed || _pointers != 1) return;
          // Only treat clearly vertical motion as a dismiss drag.
          if (_dy == 0 && e.delta.dy.abs() < e.delta.dx.abs() * 1.4) return;
          setState(() => _dy += e.delta.dy);
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedContainer(
              duration: _dy == 0
                  ? const Duration(milliseconds: 180)
                  : Duration.zero,
              transform: Matrix4.translationValues(0, _dy, 0),
              child: GestureDetector(
                onTap: () => setState(() => _chrome = !_chrome),
                child: PageView.builder(
                  controller: _pages,
                  physics: _zoomed
                      ? const NeverScrollableScrollPhysics()
                      : const PageScrollPhysics(),
                  itemCount: widget.items.length,
                  onPageChanged: (i) => setState(() {
                    _index = i;
                    _zoomed = false;
                  }),
                  itemBuilder: (_, i) => _ZoomPage(
                    item: widget.items[i],
                    isInitial: i == widget.initialIndex,
                    onZoomChanged: (z) {
                      if (z != _zoomed) setState(() => _zoomed = z);
                    },
                  ),
                ),
              ),
            ),
            IgnorePointer(
              ignoring: !_chrome,
              child: AnimatedOpacity(
                opacity: _chrome ? 1 - _dragProgress : 0,
                duration: const Duration(milliseconds: 160),
                child: Column(
                  children: [
                    _TopBar(
                      index: _index,
                      count: widget.items.length,
                      onClose: () => Navigator.pop(context),
                      onShare: _share,
                    ),
                    const Spacer(),
                    _Caption(
                      item: _item,
                      onDetails: _item.product == null
                          ? null
                          : () => _openDetails(_item.product!),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomPage extends StatefulWidget {
  const _ZoomPage({
    required this.item,
    required this.isInitial,
    required this.onZoomChanged,
  });
  final ViewerItem item;
  final bool isInitial;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomPage> createState() => _ZoomPageState();
}

class _ZoomPageState extends State<_ZoomPage>
    with SingleTickerProviderStateMixin {
  final _tc = TransformationController();
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final _curve = CurvedAnimation(
    parent: _anim,
    curve: Curves.easeOutCubic,
  );
  Matrix4Tween? _tween;
  Offset _tapAt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _tc.addListener(
      () => widget.onZoomChanged(_tc.value.getMaxScaleOnAxis() > 1.02),
    );
    _anim.addListener(() {
      if (_tween != null) _tc.value = _tween!.evaluate(_curve);
    });
  }

  void _doubleTap() {
    Haptics.tap();
    final zoomedIn = _tc.value.getMaxScaleOnAxis() > 1.02;
    final end = zoomedIn
        ? Matrix4.identity()
        : (Matrix4.identity()
            ..translate(-_tapAt.dx * 1.5, -_tapAt.dy * 1.5)
            ..scale(2.5));
    _tween = Matrix4Tween(begin: _tc.value, end: end);
    _anim
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _tc.dispose();
    super.dispose();
  }

  Widget _image() {
    final it = widget.item;
    if (it.file != null) return Image.file(File(it.file!), fit: BoxFit.contain);
    if (it.url != null) {
      return CachedNetworkImage(
        imageUrl: it.url!,
        fit: BoxFit.contain,
        placeholder: (_, __) => const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: Colors.white54,
          ),
        ),
        errorWidget: (_, __, ___) => const _NoPhoto(),
      );
    }
    return const _NoPhoto();
  }

  @override
  Widget build(BuildContext context) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 90),
      child: _image(),
    );
    return GestureDetector(
      onDoubleTapDown: (d) => _tapAt = d.localPosition,
      onDoubleTap: _doubleTap,
      child: InteractiveViewer(
        transformationController: _tc,
        minScale: 1,
        maxScale: 5,
        child: Center(
          child: widget.isInitial && widget.item.heroTag != null
              ? Hero(tag: widget.item.heroTag!, child: child)
              : child,
        ),
      ),
    );
  }
}

class _NoPhoto extends StatelessWidget {
  const _NoPhoto();
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DrugGlyph(size: 64),
        SizedBox(height: 12),
        Text(
          'No photo available'.tr(),
          style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.index,
    required this.count,
    required this.onClose,
    required this.onShare,
  });
  final int index;
  final int count;
  final VoidCallback onClose;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        8,
        MediaQuery.paddingOf(context).top + 4,
        8,
        16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xCC000000), Color(0x00000000)],
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close'.tr(),
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
          const Spacer(),
          if (count > 1)
            Text(
              '${index + 1} / $count',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          const Spacer(),
          IconButton(
            tooltip: 'Share image'.tr(),
            onPressed: onShare,
            icon: const Icon(Icons.ios_share_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.item, this.onDetails});
  final ViewerItem item;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        28,
        12,
        MediaQuery.paddingOf(context).bottom + 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0xE6000000), Color(0x00000000)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (item.subtitle != null)
                  Text(
                    item.subtitle!,
                    style: const TextStyle(
                      color: Color(0xFF7DB8FF),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
          if (item.product != null) ...[
            FavoriteButton(item.product!, size: 24, filledBackground: true),
            const SizedBox(width: 4),
          ],
          if (onDetails != null)
            FilledButton(
              onPressed: onDetails,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Details'.tr(),
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
