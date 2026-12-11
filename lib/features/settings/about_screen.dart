import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/powered_by.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final points = [
      (Icons.person_off_outlined, 'No sign-up, no account, no ads'.tr()),
      (
        Icons.cloud_off_outlined,
        'Works offline with what you have viewed'.tr(),
      ),
      (Icons.document_scanner_outlined, 'Scan barcodes and prescriptions'.tr()),
      (Icons.savings_outlined, 'Compare prices and find cheaper options'.tr()),
    ];
    return Scaffold(
      appBar: AppBar(title: Text('About'.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.lg, Sp.lg, Sp.xxl),
        children: [
          Center(
            child: Container(
              width: 92,
              height: 92,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: AppColors.primaryGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.all(Radius.circular(28)),
              ),
              child: Image.asset('assets/images/logo.png'),
            ),
          ),
          const SizedBox(height: Sp.lg),
          Center(
            child: Text('Dawa Today'.tr(), style: context.text.headlineMedium),
          ),
          Center(
            child: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (_, s) => Text(
                s.hasData ? 'Version {}'.tr(args: [s.data!.version]) : ' ',
                style: TextStyle(
                  color: pal.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: Sp.lg),
          Text(
            'The quickest way to check Egyptian drug prices, find alternatives and keep your medicines organised. Open it and search, nothing else to set up.'
                .tr(),
            textAlign: TextAlign.center,
            style: TextStyle(color: pal.textSecondary, height: 1.55),
          ),
          const SizedBox(height: Sp.xl),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(bottom: Sp.md),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: pal.primarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(p.$1, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: Sp.md),
                  Expanded(
                    child: Text(
                      p.$2,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Sp.lg),
          Container(
            padding: const EdgeInsets.all(Sp.lg),
            decoration: BoxDecoration(
              color: pal.surface,
              borderRadius: Rad.card,
              border: Border.all(color: pal.border),
            ),
            child: Column(
              children: [
                Text(
                  'Powered by'.tr(),
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                const Text(
                  'barmajha.com',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: Sp.md),
                AppButton(
                  label: 'Visit barmajha.com'.tr(),
                  icon: Icons.open_in_new_rounded,
                  kind: ButtonKind.tonal,
                  onPressed: openBarmajha,
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.lg),
          Text(
            'Drug data courtesy of dwaprices.com.'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(color: pal.textMuted, fontSize: 12.5),
          ),
          const SizedBox(height: Sp.sm),
          Center(
            child: TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'Dawa Today'.tr(),
              ),
              child: Text('Open-source licenses'.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
