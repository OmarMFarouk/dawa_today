import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/di.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/formatters.dart';
import '../../core/util/lang.dart';
import '../../data/models/product.dart';
import '../../data/models/scan_record.dart';
import '../../shared/illustrations/animated_illustration.dart';
import '../../shared/illustrations/illustration_painter.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_notice.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/pressable.dart';
import '../../shared/widgets/product_tile.dart';
import '../../shared/widgets/section_header.dart';
import '../details/details_screen.dart';
import '../library/library_cubit.dart';
import '../share/share_sheet.dart';
import '../tools/drug_picker.dart';
import '../viewer/image_viewer.dart';
import 'scan_cubit.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  // Shared singleton so history survives; always start from the pick step.
  final _cubit = sl<ScanCubit>()..reset();

  @override
  Widget build(BuildContext context) =>
      BlocProvider.value(value: _cubit, child: const _ScanView());
}

class _ScanView extends StatelessWidget {
  const _ScanView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ScanCubit, ScanState>(
      builder: (context, s) {
        final cubit = context.read<ScanCubit>();
        return PopScope(
          canPop: s.status == ScanStatus.pick,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cubit.reset();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text('Prescription scan'.tr()),
              actions: [
                if (s.status == ScanStatus.result ||
                    s.status == ScanStatus.failure)
                  TextButton.icon(
                    onPressed: cubit.reset,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text('New scan'.tr()),
                  ),
              ],
            ),
            body: AnimatedSwitcher(
              duration: Dur.base,
              child: switch (s.status) {
                ScanStatus.pick => const _PickStep(key: ValueKey('pick')),
                ScanStatus.scanning => _ScanningStep(
                  key: const ValueKey('scanning'),
                  path: s.imagePath!,
                ),
                ScanStatus.result => const _ResultStep(key: ValueKey('result')),
                ScanStatus.failure => EmptyState(
                  key: const ValueKey('fail'),
                  kind: IllustrationKind.noResults,
                  title: "Couldn't read that".tr(),
                  message: s.message ?? 'Try again with a sharper photo.'.tr(),
                  actionLabel: 'Try again'.tr(),
                  onAction: cubit.reset,
                ),
              },
            ),
          ),
        );
      },
    );
  }
}

// ── Pick ────────────────────────────────────────────────────────────────────

class _PickStep extends StatelessWidget {
  const _PickStep({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScanCubit>();
    final pal = context.pal;
    final history = context.select<ScanCubit, List<ScanRecord>>(
      (c) => c.state.history,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xxl),
      children: [
        const Center(
          child: AnimatedIllustration(IllustrationKind.scan, height: 210),
        ),
        const SizedBox(height: Sp.md),
        Text(
          'Read a prescription in seconds'.tr(),
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Sp.sm),
        Text(
          'Take a photo or choose one from your gallery. Text is read on your phone; only drug names are looked up.'
              .tr(),
          textAlign: TextAlign.center,
          style: TextStyle(color: pal.textSecondary, height: 1.45),
        ),
        const SizedBox(height: Sp.xl),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Camera'.tr(),
                icon: Icons.photo_camera_rounded,
                onPressed: () => cubit.pick(fromCamera: true),
              ),
            ),
            const SizedBox(width: Sp.md),
            Expanded(
              child: AppButton(
                label: 'Gallery'.tr(),
                icon: Icons.photo_library_rounded,
                kind: ButtonKind.tonal,
                onPressed: () => cubit.pick(fromCamera: false),
              ),
            ),
          ],
        ),
        const SizedBox(height: Sp.xl),
        const _Tips(),
        if (history.isNotEmpty) ...[
          const SizedBox(height: Sp.xl),
          SectionHeader(
            'Previous scans'.tr(),
            action: 'Clear'.tr(),
            onAction: cubit.clearHistory,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: Sp.sm),
          for (final r in history)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.sm),
              child: _HistoryTile(r),
            ),
        ],
        const SizedBox(height: Sp.lg),
      ],
    );
  }
}

class _Tips extends StatelessWidget {
  const _Tips();
  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final tips = [
      (Icons.wb_sunny_outlined, 'Use good light and avoid shadows'.tr()),
      (Icons.crop_free_rounded, 'Fill the frame with the prescription'.tr()),
      (
        Icons.pan_tool_alt_outlined,
        'Keep the paper flat and the phone steady'.tr(),
      ),
    ];
    return Container(
      padding: const EdgeInsets.all(Sp.lg),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: Rad.card,
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('For best results'.tr(), style: context.text.titleMedium),
          const SizedBox(height: Sp.md),
          for (final t in tips)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(t.$1, size: 20, color: AppColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      t.$2,
                      style: TextStyle(
                        color: pal.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile(this.record);
  final ScanRecord record;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final cubit = context.read<ScanCubit>();
    final n = record.drugs.length;
    return Dismissible(
      key: ValueKey('scan-${record.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: pal.dangerSoft,
          borderRadius: Rad.card,
        ),
        child: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
      ),
      onDismissed: (_) => cubit.deleteRecord(record),
      child: Pressable(
        onTap: () => cubit.open(record),
        child: Container(
          padding: const EdgeInsets.all(Sp.sm),
          decoration: BoxDecoration(
            color: pal.surface,
            borderRadius: Rad.card,
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(record.imagePath),
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  cacheWidth: 168,
                  errorBuilder: (_, __, ___) => Container(
                    width: 56,
                    height: 56,
                    color: pal.surfaceAlt,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: pal.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Sp.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n == 0
                          ? 'No drugs found'.tr()
                          : '{} found'.tr(args: [drugCount(n)]),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      [
                        timeAgo(record.scannedAt),
                        if (n > 0)
                          egp(
                            record.drugs.fold<double>(0, (s, p) => s + p.price),
                          ),
                      ].join(' · '),
                      style: TextStyle(color: pal.textMuted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: pal.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Scanning ────────────────────────────────────────────────────────────────

class _ScanningStep extends StatefulWidget {
  const _ScanningStep({super.key, required this.path});
  final String path;
  @override
  State<_ScanningStep> createState() => _ScanningStepState();
}

class _ScanningStepState extends State<_ScanningStep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);
  int _step = 0;
  static List<String> get _steps => [
    'Reading the text…'.tr(),
    'Spotting drug names…'.tr(),
    'Matching with the price list…'.tr(),
  ];

  @override
  void initState() {
    super.initState();
    _tick();
  }

  Future<void> _tick() async {
    while (mounted && _step < _steps.length - 1) {
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (mounted) setState(() => _step++);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.all(Sp.lg),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Rad.lg),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(widget.path), fit: BoxFit.cover),
                  Container(color: Colors.black.withValues(alpha: .25)),
                  AnimatedBuilder(
                    animation: _c,
                    builder: (_, __) => Align(
                      alignment: Alignment(
                        0,
                        -1 + 2 * Curves.easeInOut.transform(_c.value),
                      ),
                      child: Container(
                        height: 70,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primary.withValues(alpha: 0),
                              AppColors.primary.withValues(alpha: .45),
                            ],
                          ),
                          border: const Border(
                            bottom: BorderSide(color: Colors.white, width: 2.5),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Sp.xl),
          AnimatedSwitcher(
            duration: Dur.base,
            child: Text(
              _steps[_step],
              key: ValueKey(_step),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: pal.text,
              ),
            ),
          ),
          const SizedBox(height: Sp.sm),
          Text(
            'This usually takes a few seconds'.tr(),
            style: TextStyle(color: pal.textMuted),
          ),
          const SizedBox(height: Sp.lg),
        ],
      ),
    );
  }
}

// ── Result ──────────────────────────────────────────────────────────────────

class _ResultStep extends StatelessWidget {
  const _ResultStep({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ScanCubit>().state;
    final cubit = context.read<ScanCubit>();
    final pal = context.pal;
    final drugs = s.drugs;

    Future<void> addMissing() async {
      final p = await pickDrug(context, title: 'Add a missed drug'.tr());
      if (p != null) cubit.addDrug(p);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xxl),
      children: [
        Pressable(
          onTap: () => openImageViewer(context, [
            ViewerItem(
              file: s.imagePath,
              title: 'Prescription'.tr(),
              subtitle: '{} found'.tr(args: [drugCount(drugs.length)]),
            ),
          ]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Rad.lg),
            child: Stack(
              children: [
                Image.file(
                  File(s.imagePath!),
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  cacheWidth: 900,
                ),
                PositionedDirectional(
                  end: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.zoom_out_map_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'View'.tr(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Sp.lg),
        if (drugs.isEmpty) ...[
          const SizedBox(height: Sp.md),
          EmptyContent(
            kind: IllustrationKind.noResults,
            title: 'No drugs recognised'.tr(),
            message:
                'Handwriting can be tricky. Retake the photo in better light, or add the drugs by name.'
                    .tr(),
            height: 160,
          ),
          const SizedBox(height: Sp.lg),
          AppButton(
            label: 'Add a drug by name'.tr(),
            icon: Icons.add_rounded,
            onPressed: addMissing,
          ),
        ] else ...[
          Container(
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
                        '${drugs.length} drug${drugs.length == 1 ? '' : 's'} found',
                        style: TextStyle(
                          color: pal.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        egp(s.total),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          letterSpacing: -.5,
                        ),
                      ),
                      Text(
                        'Estimated total'.tr(),
                        style: TextStyle(color: pal.textMuted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Save all'.tr(),
                  icon: Icons.favorite_rounded,
                  compact: true,
                  onPressed: () => context.read<LibraryCubit>().saveAll(drugs),
                ),
              ),
              const SizedBox(width: Sp.sm),
              Expanded(
                child: AppButton(
                  label: 'Share'.tr(),
                  icon: Icons.ios_share_rounded,
                  compact: true,
                  kind: ButtonKind.tonal,
                  onPressed: () => showShareSheet(
                    context,
                    products: drugs,
                    listTitle: 'My prescription'.tr(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Sp.lg),
          for (final p in drugs)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.md),
              child: _ResultTile(product: p),
            ),
          AppButton(
            label: 'Add a missed drug'.tr(),
            icon: Icons.add_rounded,
            kind: ButtonKind.outline,
            onPressed: addMissing,
          ),
        ],
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ScanCubit>();
    final pal = context.pal;
    return ProductTile(
      product: product,
      heroScope: 'scan',
      onTap: () => Navigator.push(
        context,
        DetailsScreen.route(product, heroTag: 'scan'),
      ),
      onImageTap: () => openImageViewer(context, [
        ViewerItem.product(product, heroTag: 'scan-${product.id}'),
      ]),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 0),
          GestureDetector(
            onTap: () {
              cubit.removeDrug(product);
              showNotice(
                context,
                'Removed {}'.tr(args: [product.displayName]),
                actionLabel: 'Undo'.tr(),
                onAction: () => cubit.addDrug(product),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.remove_circle_outline_rounded,
                size: 21,
                color: pal.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
