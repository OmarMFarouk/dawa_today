import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../data/local/catalog.dart';
import '../../shared/widgets/app_notice.dart';
import '../../shared/widgets/pressable.dart';
import 'catalog_update_cubit.dart';

/// Header pill shown only when a newer drug catalogue is published.
class CatalogUpdateChip extends StatelessWidget {
  const CatalogUpdateChip({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogUpdateCubit, CatalogUpdateState>(
      builder: (context, s) {
        final meta = s.available;
        if (meta == null) return const SizedBox.shrink();
        return Pressable(
          haptic: true,
          semanticLabel: 'Update {}'.tr(args: [meta.label]),
          onTap: () => _showSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: .3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                s.downloading
                    ? SizedBox(
                        width: 13,
                        height: 13,
                        child: CircularProgressIndicator(
                          value: s.progress == 0 ? null : s.progress,
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        FontAwesomeIcons.cloudArrowDown,
                        size: 13,
                        color: Colors.white,
                      ),
                const SizedBox(width: 7),
                Text(
                  s.downloading
                      ? '${(s.progress! * 100).round()}%'
                      : 'Update {}'.tr(args: [meta.label]),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSheet(BuildContext context) {
    final cubit = context.read<CatalogUpdateCubit>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => BlocProvider.value(
        value: cubit,
        child: _UpdateSheet(parent: context),
      ),
    );
  }
}

class _UpdateSheet extends StatelessWidget {
  const _UpdateSheet({required this.parent});
  final BuildContext parent;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final cubit = context.read<CatalogUpdateCubit>();
    return BlocBuilder<CatalogUpdateCubit, CatalogUpdateState>(
      builder: (context, s) {
        final meta = s.available;
        if (meta == null) return const SizedBox(height: 120);
        Widget row(String k, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Text(k, style: TextStyle(color: pal.textMuted, fontSize: 13.5)),
              const Spacer(),
              Text(
                v,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        );
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Sp.xl, 0, Sp.xl, Sp.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New prices and drugs are available'.tr(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: Sp.md),
                row('Installed version'.tr(), Catalog.label(cubit.installed)),
                row('New version'.tr(), meta.label),
                if (meta.changed + meta.added > 0)
                  row(
                    'What changed'.tr(),
                    '{} prices · {} new drugs'.tr(
                      args: ['${meta.changed}', '${meta.added}'],
                    ),
                  ),
                if (meta.size > 0)
                  row('Download size'.tr(), '{} MB'.tr(args: [meta.mb])),
                const SizedBox(height: Sp.sm),
                Text(
                  'Nothing changes until you download. Your saved drugs are kept.'
                      .tr(),
                  style: TextStyle(
                    color: pal.textMuted,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: Sp.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: s.downloading
                            ? null
                            : () async {
                                await cubit.skip();
                                if (context.mounted) Navigator.pop(context);
                              },
                        child: Text('Skip this version'.tr()),
                      ),
                    ),
                    const SizedBox(width: Sp.md),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed: s.downloading
                            ? null
                            : () async {
                                final ok = await cubit.download();
                                if (!context.mounted) return;
                                Navigator.pop(context);
                                if (parent.mounted) {
                                  showNotice(
                                    parent,
                                    ok
                                        ? 'Catalogue updated to {}'.tr(
                                            args: [Catalog.label(cubit.installed)],
                                          )
                                        : "Couldn't download the update. Try again later."
                                              .tr(),
                                    isError: !ok,
                                  );
                                }
                              },
                        child: s.downloading
                            ? Text('${(s.progress! * 100).round()}%')
                            : Text('Download'.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
