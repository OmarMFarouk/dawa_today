import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_palette.dart';
import 'details_cubit.dart';

/// "Same ingredient" / "Same category" switch above an alternatives list.
class AltModeSwitch extends StatelessWidget {
  const AltModeSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select<DetailsCubit, AltMode>((c) => c.state.mode);
    final pal = context.pal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<AltMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: AltMode.ingredient,
              label: Text('Same ingredient'.tr()),
            ),
            ButtonSegment(
              value: AltMode.category,
              label: Text('Same category'.tr()),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (v) => context.read<DetailsCubit>().setMode(v.first),
        ),
        const SizedBox(height: 6),
        Text(
          mode == AltMode.ingredient
              ? 'Same active ingredient and dosage form.'.tr()
              : 'Includes other ingredients and forms. Ask your pharmacist first.'
                    .tr(),
          textAlign: TextAlign.center,
          style: TextStyle(color: pal.textMuted, fontSize: 12),
        ),
      ],
    );
  }
}
