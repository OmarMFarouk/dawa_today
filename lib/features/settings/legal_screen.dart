import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import 'legal_content.dart';

class LegalScreen extends StatelessWidget {
  const LegalScreen(this.doc, {super.key});
  final LegalDoc doc;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Scaffold(
      appBar: AppBar(title: Text(doc.title.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.lg, 0, Sp.lg, Sp.xxl),
        children: [
          Text(
            doc.updated.tr(),
            style: TextStyle(
              color: pal.textMuted,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final s in doc.sections) ...[
            const SizedBox(height: Sp.xl),
            Text(s.heading.tr(), style: context.text.titleMedium),
            const SizedBox(height: Sp.sm),
            Text(
              s.body.tr(),
              style: TextStyle(
                color: pal.textSecondary,
                height: 1.6,
                fontSize: 14.5,
              ),
            ),
          ],
          const SizedBox(height: Sp.xl),
        ],
      ),
    );
  }
}
