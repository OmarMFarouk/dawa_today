import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/tokens.dart';
import '../../core/util/haptics.dart';
import '../../shared/illustrations/animated_illustration.dart';
import '../../shared/illustrations/illustration_painter.dart';
import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/language_switch.dart';
import '../settings/settings_cubit.dart';

class _Page {
  const _Page(this.kind, this.title, this.body);
  final IllustrationKind kind;
  final String title;
  final String body;
}

List<_Page> get _pages => [
  _Page(
    IllustrationKind.search,
    'Every drug, every price'.tr(),
    'Search by name, active ingredient or barcode. See the price, alternatives and availability in one tap.'
        .tr(),
  ),
  _Page(
    IllustrationKind.scan,
    'Scan a prescription'.tr(),
    'Take a photo and Dawa Today reads it on your phone, lists each drug and adds up the cost.'
        .tr(),
  ),
  _Page(
    IllustrationKind.saved,
    'Yours, even offline'.tr(),
    'Save drugs and revisit your searches without a connection. No account, no sign-up. Just open and use.'
        .tr(),
  ),
];

/// First-run introduction. [replay] only pops instead of marking onboarding done.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.replay = false});
  final bool replay;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _last => _index == _pages.length - 1;

  void _finish() {
    Haptics.confirm();
    if (widget.replay) {
      Navigator.pop(context);
    } else {
      context.read<SettingsCubit>().setOnboarded(true);
    }
  }

  void _next() {
    if (_last) return _finish();
    _controller.nextPage(duration: Dur.slow, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.lg, Sp.sm, Sp.sm, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const LanguageSwitch(compact: true),
                  AnimatedOpacity(
                    opacity: _last ? 0 : 1,
                    duration: Dur.fast,
                    child: TextButton(
                      onPressed: _last ? null : _finish,
                      child: Text(
                        'Skip'.tr(),
                        style: TextStyle(
                          color: pal.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) {
                  Haptics.tap();
                  setState(() => _index = i);
                },
                itemBuilder: (_, i) {
                  final p = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Sp.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedIllustration(
                          p.kind,
                          height: 270,
                          play: i == _index,
                          delay: const Duration(milliseconds: 120),
                        ),
                        const SizedBox(height: Sp.xl),
                        Text(
                          p.title,
                          textAlign: TextAlign.center,
                          style: context.text.headlineMedium,
                        ),
                        const SizedBox(height: Sp.md),
                        Text(
                          p.body,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: pal.textSecondary,
                            height: 1.55,
                            fontSize: 15.5,
                          ),
                        ),
                        if (i == _pages.length - 1) ...[
                          const SizedBox(height: Sp.lg),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _Tag('No sign-up'.tr()),
                              _Tag('Works offline'.tr()),
                              _Tag('Free'.tr()),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.xl, 0, Sp.xl, Sp.sm),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: Dur.base,
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == _index ? 26 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index ? AppColors.primary : pal.border,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Sp.xl),
                  AppButton(
                    label: _last ? 'Get started'.tr() : 'Next'.tr(),
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: context.pal.primarySoft,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_rounded, size: 15, color: AppColors.primary),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ],
    ),
  );
}
