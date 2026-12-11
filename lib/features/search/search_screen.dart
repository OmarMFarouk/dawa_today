import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../core/util/lang.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../data/models/drug_category.dart';
import '../../data/models/product.dart';
import '../../data/remote/drugs_api.dart';
import '../../data/repos/drug_repository.dart';
import '../../shared/illustrations/illustration_painter.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/offline_banner.dart';
import '../../shared/widgets/product_tile.dart';
import '../../shared/widgets/search_field.dart';
import '../details/details_screen.dart';
import '../library/library_cubit.dart';
import '../scan/barcode_screen.dart';
import '../viewer/image_viewer.dart';
import 'filter_sheet.dart';
import 'search_cubit.dart';
import 'search_history.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.initialQuery, this.category});
  final String? initialQuery;
  final DrugCategory? category;

  static Route<void> route({String? query, DrugCategory? category}) =>
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            SearchScreen(initialQuery: query, category: category),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
        transitionDuration: Dur.base,
      );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final c = sl<SearchCubit>();
        if (category != null) c.browseCategory(category!);
        if (initialQuery != null) c.submit(initialQuery);
        return c;
      },
      child: _SearchView(
        initialQuery: initialQuery,
        startedWithCategory: category != null,
      ),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView({this.initialQuery, required this.startedWithCategory});
  final String? initialQuery;
  final bool startedWithCategory;
  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  late final _controller = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pick(String term) {
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    context.read<SearchCubit>().submit(term);
    context.read<LibraryCubit>().recordSearch(term);
  }

  Future<void> _scanBarcode() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScreen()),
    );
    if (code != null && mounted) _pick(code);
  }

  Future<void> _filters() async {
    final cubit = context.read<SearchCubit>();
    final f = await showFilterSheet(context, cubit.state.filters);
    if (f != null) cubit.setFilters(f);
  }

  void _open(Product p) {
    final q = context.read<SearchCubit>().state.query;
    if (q.trim().length >= 2) context.read<LibraryCubit>().recordSearch(q);
    Navigator.push(context, DetailsScreen.route(p, heroTag: 'search'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const OfflineBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, Sp.lg, 0),
              child: Row(
                children: [
                  const BackButton(),
                  Expanded(
                    child: BlocBuilder<SearchCubit, SearchState>(
                      buildWhen: (a, b) => a.query != b.query,
                      builder: (context, s) => AppSearchField(
                        controller: _controller,
                        autofocus:
                            widget.initialQuery == null &&
                            !widget.startedWithCategory,
                        onChanged: context.read<SearchCubit>().onChanged,
                        onSubmitted: (q) {
                          context.read<SearchCubit>().submit(q);
                          context.read<LibraryCubit>().recordSearch(q);
                        },
                        actions: [
                          if (s.query.isNotEmpty)
                            IconButton(
                              tooltip: 'Clear'.tr(),
                              icon: const Icon(Icons.close_rounded, size: 20),
                              onPressed: () {
                                _controller.clear();
                                context.read<SearchCubit>().clear();
                              },
                            )
                          else
                            IconButton(
                              tooltip: 'Scan barcode'.tr(),
                              icon: const Icon(
                                Icons.qr_code_scanner_rounded,
                                color: AppColors.primary,
                              ),
                              onPressed: _scanBarcode,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _FilterBar(onOpenFilters: _filters),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, s) => AnimatedSwitcher(
                  duration: Dur.fast,
                  child: KeyedSubtree(
                    key: ValueKey(
                      s.status == SearchStatus.loading && s.results.isEmpty
                          ? 'skeleton'
                          : s.status.name,
                    ),
                    child: _body(context, s),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, SearchState s) {
    final cubit = context.read<SearchCubit>();
    switch (s.status) {
      case SearchStatus.idle:
        return ListView(
          padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xl),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            SearchHistory(onPick: _pick),
            const _IdleHint(),
          ],
        );
      case SearchStatus.loading when s.results.isEmpty:
        return const ProductListSkeleton();
      case SearchStatus.error:
        final offline = s.error == ApiFailure.offline;
        return EmptyState(
          kind: offline ? IllustrationKind.offline : IllustrationKind.noResults,
          title: offline ? 'No connection'.tr() : 'Something went wrong'.tr(),
          message: offline
              ? 'We could not reach the server and have nothing saved for this search yet.'
                    .tr()
              : 'The search service is not responding right now. Browse by category or open saved drugs instead.'
                    .tr(),
          actionLabel: 'Try again'.tr(),
          onAction: cubit.retry,
        );
      case SearchStatus.empty:
        return EmptyState(
          kind: IllustrationKind.noResults,
          title: 'No matches'.tr(),
          message:
              'Nothing found for "{}". Check the spelling or try the active ingredient.'
                  .tr(args: [s.query]),
        );
      case SearchStatus.loading:
      case SearchStatus.success:
        final list = s.visible;
        if (list.isEmpty) {
          return EmptyState(
            kind: IllustrationKind.noResults,
            title: 'Filtered out'.tr(),
            message: 'There are {} results, but none match your filters.'.tr(
              args: ['${s.results.length}'],
            ),
            actionLabel: 'Clear filters'.tr(),
            onAction: () =>
                cubit.setFilters(SearchFilters(category: s.filters.category)),
          );
        }
        return Column(
          children: [
            if (s.status == SearchStatus.loading)
              const LinearProgressIndicator(minHeight: 2),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xs),
              child: Row(
                children: [
                  Text(
                    resultCount(list.length),
                    style: TextStyle(
                      color: context.pal.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (s.source == DataSource.cacheOffline) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.offline_pin_rounded,
                      size: 15,
                      color: context.pal.textMuted,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'Saved copy'.tr(),
                      style: TextStyle(
                        color: context.pal.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xl),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: Sp.md),
                itemBuilder: (_, i) {
                  final p = list[i];
                  return ProductTile(
                    key: ValueKey(p.id),
                    product: p,
                    heroScope: 'search',
                    highlight: s.query,
                    onTap: () => _open(p),
                    onImageTap: () => openImageViewer(context, [
                      for (final e in list)
                        ViewerItem.product(e, heroTag: 'search-${e.id}'),
                    ], index: i),
                  );
                },
              ),
            ),
          ],
        );
    }
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.onOpenFilters});
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchCubit, SearchState>(
      buildWhen: (a, b) => a.filters != b.filters || a.sort != b.sort,
      builder: (context, s) {
        final cubit = context.read<SearchCubit>();
        final n = s.filters.activeCount;
        return SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Sp.lg, vertical: 8),
            children: [
              _Btn(
                icon: Icons.tune_rounded,
                label: n == 0
                    ? 'Filters'.tr()
                    : 'Filters · {}'.tr(args: ['$n']),
                active: n > 0,
                onTap: onOpenFilters,
              ),
              const SizedBox(width: 8),
              PopupMenuButton<SortMode>(
                tooltip: 'Sort'.tr(),
                initialValue: s.sort,
                onSelected: cubit.setSort,
                shape: RoundedRectangleBorder(borderRadius: Rad.card),
                itemBuilder: (_) => [
                  for (final m in SortMode.values)
                    PopupMenuItem(value: m, child: Text(m.title)),
                ],
                child: _Btn(
                  icon: Icons.swap_vert_rounded,
                  label: s.sort.title,
                  active: s.sort != SortMode.relevance,
                ),
              ),
              if (s.filters.category != null) ...[
                const SizedBox(width: 8),
                _Btn(
                  icon: Icons.close_rounded,
                  label: s.filters.category!.title,
                  active: true,
                  onTap: () =>
                      cubit.setFilters(s.filters.copyWith(clearCategory: true)),
                ),
              ],
              if (s.filters.stock != StockFilter.all) ...[
                const SizedBox(width: 8),
                _Btn(
                  icon: Icons.close_rounded,
                  label: s.filters.stock == StockFilter.shortage
                      ? 'In shortage'.tr()
                      : 'Available'.tr(),
                  active: true,
                  onTap: () => cubit.setFilters(
                    s.filters.copyWith(stock: StockFilter.all),
                  ),
                ),
              ],
              if (s.filters.form != null) ...[
                const SizedBox(width: 8),
                _Btn(
                  icon: Icons.close_rounded,
                  label: s.filters.form!.title,
                  active: true,
                  onTap: () =>
                      cubit.setFilters(s.filters.copyWith(clearForm: true)),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({
    required this.icon,
    required this.label,
    this.active = false,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active ? pal.primarySoft : pal.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? AppColors.primary.withValues(alpha: .4)
                : pal.border,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 17,
              color: active ? AppColors.primary : pal.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: active ? AppColors.primary : pal.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IdleHint extends StatelessWidget {
  const _IdleHint();
  @override
  Widget build(BuildContext context) {
    final hasHistory = context
        .watch<LibraryCubit>()
        .state
        .recentSearches
        .isNotEmpty;
    if (hasHistory) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: Sp.xxl),
      child: EmptyContent(
        kind: IllustrationKind.search,
        title: 'Find any drug'.tr(),
        message:
            'Type a brand name, an active ingredient, or scan a barcode. Your searches will show up here.'
                .tr(),
        height: 170,
      ),
    );
  }
}
