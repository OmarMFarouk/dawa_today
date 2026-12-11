import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/net/connectivity_cubit.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/formatters.dart';
import '../../core/util/lang.dart';
import '../../data/models/product.dart';
import '../../shared/illustrations/illustration_painter.dart';
import '../../shared/widgets/app_notice.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/offline_banner.dart';
import '../../shared/widgets/product_tile.dart';
import '../details/details_screen.dart';
import '../library/library_cubit.dart';
import '../search/search_screen.dart';
import '../share/share_sheet.dart';
import '../viewer/image_viewer.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});
  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  String _q = '';

  Future<void> _refresh() async {
    if (!context.read<ConnectivityCubit>().state) {
      showNotice(
        context,
        "You're offline. Prices will update when you reconnect.".tr(),
        isError: true,
      );
      return;
    }
    await context.read<LibraryCubit>().refreshFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LibraryCubit, LibraryState>(
      listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
      listener: (context, s) =>
          showNotice(context, s.notice!.text, isError: s.notice!.isError),
      builder: (context, s) {
        final all = s.favorites;
        final list = _q.isEmpty
            ? all
            : all
                  .where(
                    (p) =>
                        p.displayName.toLowerCase().contains(_q) ||
                        (p.active ?? '').toLowerCase().contains(_q),
                  )
                  .toList();
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const OfflineBanner(),
                _Header(
                  count: all.length,
                  total: s.favoritesTotal,
                  refreshing: s.refreshing,
                  onShare: all.isEmpty
                      ? null
                      : () => showShareSheet(
                          context,
                          products: all,
                          listTitle: 'My medicines'.tr(),
                        ),
                ),
                if (all.length > 5)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.sm),
                    child: TextField(
                      onChanged: (v) =>
                          setState(() => _q = v.trim().toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Search saved'.tr(),
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: context.pal.surface,
                        contentPadding: EdgeInsets.zero,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Rad.md),
                          borderSide: BorderSide(color: context.pal.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(Rad.md),
                          borderSide: BorderSide(color: context.pal.border),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: !s.loaded
                      ? const ProductListSkeleton()
                      : all.isEmpty
                      ? EmptyState(
                          kind: IllustrationKind.emptySaved,
                          title: 'Nothing saved yet'.tr(),
                          message:
                              'Tap the heart on any drug to keep it here, with its price, even without internet.'
                                  .tr(),
                          actionLabel: 'Find a drug'.tr(),
                          onAction: () =>
                              Navigator.push(context, SearchScreen.route()),
                        )
                      : RefreshIndicator(
                          onRefresh: _refresh,
                          child: list.isEmpty
                              ? ListView(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(Sp.xxl),
                                      child: Center(
                                        child: Text(
                                          'No saved drug matches "{}"'.tr(
                                            args: [_q],
                                          ),
                                          style: TextStyle(
                                            color: context.pal.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  padding: const EdgeInsets.fromLTRB(
                                    Sp.lg,
                                    Sp.sm,
                                    Sp.lg,
                                    Sp.xl,
                                  ),
                                  itemCount: list.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(height: Sp.md),
                                  itemBuilder: (_, i) => _SavedItem(
                                    product: list[i],
                                    all: list,
                                    index: i,
                                  ),
                                ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.count,
    required this.total,
    required this.refreshing,
    this.onShare,
  });
  final int count;
  final double total;
  final bool refreshing;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.lg, Sp.sm, Sp.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Saved'.tr(), style: context.text.headlineMedium),
              ),
              if (onShare != null)
                IconButton(
                  tooltip: 'Share list'.tr(),
                  onPressed: onShare,
                  icon: const Icon(Icons.ios_share_rounded),
                ),
            ],
          ),
          if (count > 0)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: Sp.md, top: 4),
              child: Container(
                padding: const EdgeInsets.all(Sp.lg),
                decoration: BoxDecoration(
                  color: pal.primarySoft,
                  borderRadius: Rad.card,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '{} · basket total'.tr(args: [drugCount(count)]),
                            style: TextStyle(
                              color: pal.textSecondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            egp(total),
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                              letterSpacing: -.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (refreshing)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    else
                      Text(
                        'Pull to update prices'.tr(),
                        style: TextStyle(
                          color: pal.textMuted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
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

class _SavedItem extends StatelessWidget {
  const _SavedItem({
    required this.product,
    required this.all,
    required this.index,
  });
  final Product product;
  final List<Product> all;
  final int index;

  @override
  Widget build(BuildContext context) {
    final lib = context.read<LibraryCubit>();
    final pal = context.pal;
    return Dismissible(
      key: ValueKey('saved-${product.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 22),
        decoration: BoxDecoration(
          color: pal.dangerSoft,
          borderRadius: Rad.card,
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
      ),
      onDismissed: (_) {
        lib.toggleFavorite(product);
        showNotice(
          context,
          'Removed {}'.tr(args: [product.displayName]),
          actionLabel: 'Undo'.tr(),
          onAction: () => lib.restore(product),
        );
      },
      child: ProductTile(
        product: product,
        heroScope: 'saved',
        onTap: () => Navigator.push(
          context,
          DetailsScreen.route(product, heroTag: 'saved'),
        ),
        onImageTap: () => openImageViewer(context, [
          for (final e in all) ViewerItem.product(e, heroTag: 'saved-${e.id}'),
        ], index: index),
      ),
    );
  }
}
