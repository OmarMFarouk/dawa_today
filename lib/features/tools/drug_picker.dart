import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../data/models/product.dart';
import '../../shared/widgets/product_tile.dart';
import '../../shared/widgets/search_field.dart';
import '../library/library_cubit.dart';
import '../search/search_cubit.dart';

/// Bottom sheet that returns one drug: search, or pick from saved / recent.
Future<Product?> pickDrug(BuildContext context, {String? title}) {
  return showModalBottomSheet<Product>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .9,
    ),
    builder: (_) => BlocProvider(
      create: (_) => sl<SearchCubit>(),
      child: _Picker(title: title ?? 'Choose a drug'.tr()),
    ),
  );
}

class _Picker extends StatelessWidget {
  const _Picker({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .85,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleLarge),
                  const SizedBox(height: Sp.md),
                  AppSearchField(
                    autofocus: false,
                    onChanged: context.read<SearchCubit>().onChanged,
                    onSubmitted: context.read<SearchCubit>().submit,
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<SearchCubit, SearchState>(
                builder: (context, s) {
                  if (s.status == SearchStatus.idle)
                    return const _Suggestions();
                  if (s.status == SearchStatus.loading && s.results.isEmpty)
                    return const ProductListSkeleton();
                  if (s.results.isEmpty) {
                    return Center(
                      child: Text(
                        s.status == SearchStatus.error
                            ? 'Could not search right now'.tr()
                            : 'No matches'.tr(),
                        style: TextStyle(color: context.pal.textSecondary),
                      ),
                    );
                  }
                  return _List(s.results);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List(this.items);
  final List<Product> items;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xl),
    itemCount: items.length,
    separatorBuilder: (_, __) => const SizedBox(height: Sp.md),
    itemBuilder: (_, i) => ProductTile(
      product: items[i],
      onTap: () => Navigator.pop(context, items[i]),
      trailing: const Padding(
        padding: EdgeInsets.all(8),
        child: Icon(Icons.add_circle_rounded, color: AppColors.primary),
      ),
    ),
  );
}

class _Suggestions extends StatelessWidget {
  const _Suggestions();
  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryCubit>().state;
    final seen = <int>{};
    final items = [
      ...lib.favorites,
      ...lib.recents,
    ].where((p) => seen.add(p.id)).take(12).toList();
    if (items.isEmpty) {
      return Center(
        child: Text(
          'Search for a drug above'.tr(),
          style: TextStyle(color: context.pal.textSecondary),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xl),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Sp.sm),
          child: Text(
            'Saved & recent'.tr(),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: context.pal.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        for (final p in items)
          Padding(
            padding: const EdgeInsets.only(bottom: Sp.md),
            child: ProductTile(
              product: p,
              onTap: () => Navigator.pop(context, p),
              trailing: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.add_circle_rounded, color: AppColors.primary),
              ),
            ),
          ),
      ],
    );
  }
}
