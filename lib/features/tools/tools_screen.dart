import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/chevron.dart';
import '../../shared/widgets/pressable.dart';
import '../scan/barcode_screen.dart';
import '../scan/scan_screen.dart';
import '../search/search_screen.dart';
import 'compare_screen.dart';
import 'savings_screen.dart';

class ToolDef {
  const ToolDef(this.icon, this.title, this.blurb, this.color, this.open);
  final IconData icon;
  final String title;
  final String blurb;
  final Color color;
  final Future<void> Function(BuildContext) open;
}

final tools = <ToolDef>[
  ToolDef(
    FontAwesomeIcons.fileLines,
    'Scan prescription'.tr(),
    'Photograph a prescription and get every drug with prices.'.tr(),
    AppColors.primary,
    (c) => Navigator.push(
      c,
      MaterialPageRoute<void>(builder: (_) => const ScanScreen()),
    ),
  ),
  ToolDef(
    FontAwesomeIcons.barcode,
    'Scan barcode'.tr(),
    'Point at a box to find the exact drug in one second.'.tr(),
    AppColors.indigo,
    (c) async {
      final code = await Navigator.push<String>(
        c,
        MaterialPageRoute(builder: (_) => const BarcodeScreen()),
      );
      if (code != null && c.mounted)
        await Navigator.push(c, SearchScreen.route(query: code));
    },
  ),
  ToolDef(
    FontAwesomeIcons.scaleBalanced,
    'Compare drugs'.tr(),
    'Put up to three drugs side by side and spot the cheapest.'.tr(),
    const Color(0xFF0E9F6E),
    (c) => Navigator.push(
      c,
      MaterialPageRoute<void>(builder: (_) => const CompareScreen()),
    ),
  ),
  ToolDef(
    FontAwesomeIcons.piggyBank,
    'Find cheaper'.tr(),
    'Same-category alternatives, ranked by how much you save.'.tr(),
    AppColors.amber,
    (c) => Navigator.push(
      c,
      MaterialPageRoute<void>(builder: (_) => const SavingsScreen()),
    ),
  ),
];

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.lg, Sp.lg, Sp.xl),
          children: [
            Text('Tools'.tr(), style: context.text.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'Quick ways to get answers'.tr(),
              style: TextStyle(color: context.pal.textSecondary),
            ),
            const SizedBox(height: Sp.xl),
            for (final t in tools) ...[
              ToolCard(t),
              const SizedBox(height: Sp.md),
            ],
          ],
        ),
      ),
    );
  }
}

class ToolCard extends StatelessWidget {
  const ToolCard(this.tool, {super.key});
  final ToolDef tool;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Pressable(
      haptic: true,
      onTap: () => tool.open(context),
      child: Container(
        padding: const EdgeInsets.all(Sp.lg),
        decoration: BoxDecoration(
          color: pal.surface,
          borderRadius: BorderRadius.circular(Rad.lg),
          border: Border.all(color: pal.border),
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: tool.color.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(tool.icon, color: tool.color, size: 22),
            ),
            const SizedBox(width: Sp.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tool.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tool.blurb,
                    style: TextStyle(
                      color: pal.textSecondary,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Chevron(color: pal.textMuted),
          ],
        ),
      ),
    );
  }
}
