import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/formatters.dart';
import '../../data/models/product.dart';
import '../../shared/illustrations/illustration_painter.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/offline_banner.dart';
import '../../shared/widgets/pill.dart';
import '../../shared/widgets/product_tile.dart';
import '../details/alt_mode_switch.dart';
import '../details/details_cubit.dart';
import '../details/details_screen.dart';
import 'drug_picker.dart';

/// Pick a drug, see cheaper same-category alternatives and the saving.
class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});
  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  Product? _product;

  Future<void> _choose() async {
    final p = await pickDrug(context, title: 'Which drug do you take?'.tr());
    if (p != null && mounted) setState(() => _product = p);
  }

  @override
  Widget build(BuildContext context) {
    final p = _product;
    return Scaffold(
      appBar: AppBar(title: Text('Find cheaper'.tr())),
      body: p == null
          ? EmptyState(
              kind: IllustrationKind.saved,
              title: 'Spend less on the same need'.tr(),
              message:
                  "Choose a drug and we'll list cheaper alternatives, cheapest first."
                      .tr(),
              actionLabel: 'Choose a drug'.tr(),
              onAction: _choose,
            )
          : BlocProvider(
              key: ValueKey(p.id),
              create: (_) => sl<DetailsCubit>(param1: p)..load(),
              child: _Result(product: p, onChange: _choose),
            ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.product, required this.onChange});
  final Product product;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Column(
      children: [
        const OfflineBanner(),
        Expanded(
          child: BlocBuilder<DetailsCubit, DetailsState>(
            builder: (context, s) {
              final cheaper = s.alternatives
                  .where((a) => a.savings > 0.5)
                  .toList();
              final best = cheaper.isEmpty
                  ? null
                  : cheaper.reduce((a, b) => a.savings >= b.savings ? a : b);
              return ListView(
                padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.lg, Sp.xxl),
                children: [
                  AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Your drug'.tr(),
                                style: TextStyle(
                                  color: pal.textMuted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                product.displayName,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                egp(product.price),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppButton(
                          label: 'Change'.tr(),
                          kind: ButtonKind.tonal,
                          expand: false,
                          compact: true,
                          onPressed: onChange,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.lg),
                  const AltModeSwitch(),
                  const SizedBox(height: Sp.lg),
                  if (best != null)
                    Container(
                      padding: const EdgeInsets.all(Sp.lg),
                      decoration: BoxDecoration(
                        color: pal.successSoft,
                        borderRadius: Rad.card,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.savings_rounded,
                            color: Color(0xFF0B7A55),
                            size: 30,
                          ),
                          const SizedBox(width: Sp.md),
                          Expanded(
                            child: Text(
                              'Save up to {} ({}%) with {}'.tr(
                                args: [
                                  egp(best.savings),
                                  (best.savings / product.price * 100)
                                      .toStringAsFixed(0),
                                  best.product.displayName,
                                ],
                              ),
                              style: const TextStyle(
                                color: Color(0xFF0B7A55),
                                fontWeight: FontWeight.w800,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: Sp.lg),
                  if (s.loading && s.alternatives.isEmpty)
                    const SizedBox(
                      height: 360,
                      child: ProductListSkeleton(
                        count: 4,
                        padding: EdgeInsets.zero,
                      ),
                    )
                  else if (s.alternatives.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: Sp.xl),
                      child: Text(
                        s.failed
                            ? 'Connect to the internet to look up alternatives.'
                                  .tr()
                            : 'No alternatives found for this drug.'.tr(),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: pal.textSecondary),
                      ),
                    )
                  else
                    for (final a in s.alternatives)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Sp.md),
                        child: ProductTile(
                          product: a.product,
                          onTap: () => Navigator.push(
                            context,
                            DetailsScreen.route(a.product),
                          ),
                          badge: a.savings > 0.5
                              ? Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 4,
                                  ),
                                  child: Pill(
                                    'Save {}'.tr(
                                      args: [a.savings.toStringAsFixed(0)],
                                    ),
                                    color: const Color(0xFF0B7A55),
                                    background: pal.successSoft,
                                  ),
                                )
                              : null,
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
