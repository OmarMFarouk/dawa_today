import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/net/connectivity_cubit.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';

/// Slim notice that collapses away when the device is online.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityCubit>().state;
    final pal = context.pal;
    return AnimatedSize(
      duration: Dur.base,
      curve: Curves.easeOutCubic,
      child: online
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              color: pal.warningSoft,
              padding: const EdgeInsets.symmetric(
                horizontal: Sp.lg,
                vertical: 8,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 16,
                    color: Color(0xFFB45309),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message ?? "You're offline · showing saved data".tr(),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
