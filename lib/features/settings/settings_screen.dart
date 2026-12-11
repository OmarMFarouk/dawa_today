import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/di.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../data/local/catalog.dart';
import '../../data/repos/drug_repository.dart';
import '../../data/repos/settings_repository.dart';
import '../../shared/widgets/app_notice.dart';
import '../../shared/widgets/chevron.dart';
import '../../shared/widgets/language_switch.dart';
import '../../shared/widgets/powered_by.dart';
import '../../shared/widgets/pressable.dart';
import '../home/catalog_update_cubit.dart';
import '../library/library_cubit.dart';
import '../onboarding/onboarding_screen.dart';
import '../scan/scan_cubit.dart';
import 'about_screen.dart';
import 'legal_content.dart';
import 'legal_screen.dart';
import 'settings_cubit.dart';

const _playUrl =
    'https://play.google.com/store/apps/details?id=com.barmajha.dawatoday';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String body,
    String action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>();
    final s = settings.state;
    final lib = context.read<LibraryCubit>();
    final pal = context.pal;
    void push(Widget w) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => w));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.lg, Sp.lg, Sp.xl),
          children: [
            Text('Settings'.tr(), style: context.text.headlineMedium),
            const SizedBox(height: Sp.lg),
            _Group('Appearance'.tr(), [
              _Block(title: 'Language'.tr(), child: const LanguageSwitch()),
              _Block(
                title: 'Theme'.tr(),
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'.tr()),
                      icon: Icon(Icons.brightness_auto_rounded, size: 18),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'.tr()),
                      icon: Icon(Icons.light_mode_rounded, size: 18),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'.tr()),
                      icon: Icon(Icons.dark_mode_rounded, size: 18),
                    ),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) => settings.setTheme(v.first),
                ),
              ),
              _Block(
                title: 'Text size'.tr(),
                child: SegmentedButton<TextSize>(
                  showSelectedIcon: false,
                  segments: [
                    for (final t in TextSize.values)
                      ButtonSegment(value: t, label: Text(t.title)),
                  ],
                  selected: {s.textSize},
                  onSelectionChanged: (v) => settings.setTextSize(v.first),
                ),
              ),
            ]),
            _Group('Preferences'.tr(), [
              _Switch(
                Icons.vibration_rounded,
                'Haptic feedback'.tr(),
                'Gentle taps on buttons and choices'.tr(),
                s.haptics,
                settings.setHaptics,
              ),
              _Switch(
                Icons.data_saver_on_rounded,
                'Data saver'.tr(),
                'Skip loading drug photos to use less data'.tr(),
                s.dataSaver,
                settings.setDataSaver,
              ),
            ]),
            _Group('Data & storage'.tr(), [
              _Tile(
                Icons.cloud_sync_outlined,
                'Drug catalogue'.tr(),
                'Version {} · tap to check for updates'.tr(
                  args: [Catalog.label(sl<CatalogUpdateCubit>().installed)],
                ),
                () async {
                  showNotice(context, 'Checking…'.tr());
                  final r = await sl<CatalogUpdateCubit>().check(manual: true);
                  if (!context.mounted) return;
                  showNotice(
                    context,
                    switch (r) {
                      CheckResult.available =>
                        'Update available. Tap Update in the home header.'.tr(),
                      CheckResult.upToDate => "You're up to date".tr(),
                      CheckResult.failed =>
                        "Couldn't reach the update server. Try again later."
                            .tr(),
                    },
                    isError: r == CheckResult.failed,
                  );
                },
              ),
              _Switch(
                Icons.download_for_offline_outlined,
                'Auto-download catalogue updates'.tr(),
                'Get new prices and drugs in the background. Off by default'
                    .tr(),
                s.autoCatalog,
                (v) {
                  settings.setAutoCatalog(v);
                  if (v) sl<CatalogUpdateCubit>().download();
                },
              ),
              _Tile(
                Icons.history_rounded,
                'Clear search history'.tr(),
                'Recent and frequent searches'.tr(),
                () {
                  lib.clearSearches();
                  showNotice(context, 'Search history cleared'.tr());
                },
              ),
              _Tile(
                Icons.visibility_off_outlined,
                'Clear recently viewed'.tr(),
                null,
                () {
                  lib.clearRecents();
                  showNotice(context, 'Recently viewed cleared'.tr());
                },
              ),
              _Tile(
                Icons.document_scanner_outlined,
                'Clear scan history'.tr(),
                'Removes saved prescription photos'.tr(),
                () async {
                  await sl<ScanCubit>().clearHistory();
                  if (context.mounted)
                    showNotice(context, 'Scan history cleared'.tr());
                },
              ),
              _Tile(
                Icons.cleaning_services_outlined,
                'Clear offline cache'.tr(),
                'Downloaded results and photos. Saved drugs are kept'.tr(),
                () async {
                  await sl<DrugRepository>().clearCache();
                  await DefaultCacheManager().emptyCache();
                  if (context.mounted)
                    showNotice(context, 'Offline cache cleared'.tr());
                },
              ),
              _Tile(
                Icons.delete_outline_rounded,
                'Remove all saved drugs'.tr(),
                null,
                () async {
                  if (await _confirm(
                        context,
                        'Remove all saved drugs?'.tr(),
                        'This deletes your whole saved list from this phone.'
                            .tr(),
                        'Remove all'.tr(),
                      ) &&
                      context.mounted) {
                    await lib.clearFavorites();
                    if (context.mounted)
                      showNotice(context, 'Saved list cleared'.tr());
                  }
                },
                danger: true,
              ),
            ]),
            _Group('Dawa Today'.tr(), [
              _Tile(
                Icons.slideshow_rounded,
                'Replay introduction'.tr(),
                null,
                () => push(const OnboardingScreen(replay: true)),
              ),
              _Tile(
                Icons.ios_share_rounded,
                'Share the app'.tr(),
                'Tell a friend or a pharmacist'.tr(),
                () => SharePlus.instance.share(
                  ShareParams(
                    text:
                        'Dawa Today: Egyptian drug prices, barcode and prescription scanner. No sign-up needed.\n{}'
                            .tr(args: [_playUrl]),
                  ),
                ),
              ),
              _Tile(
                Icons.star_outline_rounded,
                'Rate on Google Play'.tr(),
                null,
                () => launchUrl(
                  Uri.parse(_playUrl),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ]),
            _Group('Legal & about'.tr(), [
              _Tile(
                Icons.privacy_tip_outlined,
                'Privacy Policy'.tr(),
                null,
                () => push(const LegalScreen(privacyPolicy)),
              ),
              _Tile(
                Icons.description_outlined,
                'Terms & Conditions'.tr(),
                null,
                () => push(const LegalScreen(terms)),
              ),
              _Tile(
                Icons.health_and_safety_outlined,
                'Medical disclaimer'.tr(),
                null,
                () => push(const LegalScreen(disclaimer)),
              ),
              _Tile(
                Icons.info_outline_rounded,
                'About Dawa Today'.tr(),
                null,
                () => push(const AboutScreen()),
              ),
            ]),
            const SizedBox(height: Sp.md),
            Center(
              child: Column(
                children: [
                  FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (_, snap) => Text(
                      snap.hasData
                          ? 'Version {}'.tr(args: [snap.data!.version])
                          : ' ',
                      style: TextStyle(
                        color: pal.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const PoweredBy(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.only(bottom: Sp.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: Sp.sm),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                color: pal.textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 12,
                letterSpacing: .8,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: pal.surface,
              borderRadius: Rad.card,
              border: Border.all(color: pal.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) Divider(indent: 56, color: pal.border),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Sp.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: Sp.md),
        SizedBox(width: double.infinity, child: child),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(
    this.icon,
    this.title,
    this.subtitle,
    this.onTap, {
    this.danger = false,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final color = danger ? AppColors.red : AppColors.primary;
    return Pressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sp.lg, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: Sp.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: danger ? AppColors.red : null,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: pal.textMuted,
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                    ),
                ],
              ),
            ),
            Chevron(size: 13, color: pal.textMuted),
          ],
        ),
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch(
    this.icon,
    this.title,
    this.subtitle,
    this.value,
    this.onChanged,
  );
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.lg, 6, Sp.md, 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: Sp.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: pal.textMuted,
                    fontSize: 12.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
