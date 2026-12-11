import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/haptics.dart';
import '../../data/models/drug_category.dart';
import '../../data/models/drug_form.dart';
import '../../shared/widgets/app_button.dart';
import 'search_cubit.dart';

Future<SearchFilters?> showFilterSheet(
  BuildContext context,
  SearchFilters current,
) {
  return showModalBottomSheet<SearchFilters>(
    context: context,
    isScrollControlled: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .85,
    ),
    builder: (_) => _FilterSheet(current),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet(this.initial);
  final SearchFilters initial;
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late SearchFilters _f = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.lg),
            child: Row(
              children: [
                Text('Filters'.tr(), style: context.text.titleLarge),
                const Spacer(),
                TextButton(
                  onPressed: () => setState(() => _f = const SearchFilters()),
                  child: Text('Reset'.tr()),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.lg),
              shrinkWrap: true,
              children: [
                _Label('Availability'.tr()),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (v, label) in [
                      (StockFilter.all, 'All'.tr()),
                      (StockFilter.available, 'Available'.tr()),
                      (StockFilter.shortage, 'In shortage'.tr()),
                    ])
                      _Choice(
                        label,
                        _f.stock == v,
                        () => setState(() => _f = _f.copyWith(stock: v)),
                      ),
                  ],
                ),
                _Label('Form'.tr()),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Choice(
                      'Any'.tr(),
                      _f.form == null,
                      () => setState(() => _f = _f.copyWith(clearForm: true)),
                    ),
                    for (final form in DrugForm.values)
                      _Choice(
                        form.title,
                        _f.form == form,
                        () => setState(() => _f = _f.copyWith(form: form)),
                      ),
                  ],
                ),
                _Label('Category'.tr()),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Choice(
                      'Any'.tr(),
                      _f.category == null,
                      () =>
                          setState(() => _f = _f.copyWith(clearCategory: true)),
                    ),
                    for (final c in DrugCategory.list)
                      _Choice(
                        c.title,
                        _f.category == c,
                        () => setState(() => _f = _f.copyWith(category: c)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.lg),
            child: AppButton(
              label: 'Show results'.tr(),
              onPressed: () => Navigator.pop(context, _f),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Sp.lg, bottom: Sp.sm),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w800,
        color: context.pal.textSecondary,
        fontSize: 13,
      ),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, this.selected, this.onTap);
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return GestureDetector(
      onTap: () {
        Haptics.tap();
        onTap();
      },
      child: AnimatedContainer(
        duration: Dur.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : pal.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : pal.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : pal.text,
          ),
        ),
      ),
    );
  }
}
