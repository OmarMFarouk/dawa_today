import 'package:flutter/material.dart';

import '../../core/util/haptics.dart';

/// Single place for transient messages (replaces ad-hoc toasts/snackbars).
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showNotice(
  BuildContext context,
  String text, {
  bool isError = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  if (isError) Haptics.confirm();
  return m.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_outline_rounded,
              size: 20,
              color: isError
                  ? const Color(0xFFFF8A8A)
                  : const Color(0xFF7BE0B0),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
        duration: const Duration(seconds: 3),
      ),
  );
}
