import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../illustrations/animated_illustration.dart';
import '../illustrations/illustration_painter.dart';
import 'app_button.dart';

/// Illustration + copy + optional action, sized to its content.
class EmptyContent extends StatelessWidget {
  const EmptyContent({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.height = 190,
  });

  final IllustrationKind kind;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double height;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedIllustration(kind, height: height),
        const SizedBox(height: Sp.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Sp.sm),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: pal.textSecondary, height: 1.45),
        ),
        if (actionLabel != null) ...[
          const SizedBox(height: Sp.xl),
          AppButton(label: actionLabel!, onPressed: onAction, expand: false),
        ],
      ],
    );
  }
}

/// Centered, scrollable empty/error screen body.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.height = 190,
  });

  final IllustrationKind kind;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final double height;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Sp.xl),
      child: EmptyContent(
        kind: kind,
        title: title,
        message: message,
        actionLabel: actionLabel,
        onAction: onAction,
        height: height,
      ),
    ),
  );
}
