import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/net/connectivity_cubit.dart';
import '../core/theme/app_theme.dart';
import '../data/repos/settings_repository.dart';
import '../features/home/catalog_update_cubit.dart';
import '../features/library/library_cubit.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_cubit.dart';
import 'di.dart';
import 'shell.dart';

class DawaApp extends StatelessWidget {
  const DawaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: sl<SettingsCubit>()),
        BlocProvider.value(value: sl<ConnectivityCubit>()),
        BlocProvider.value(value: sl<LibraryCubit>()),
        BlocProvider.value(value: sl<CatalogUpdateCubit>()),
      ],
      child: BlocBuilder<SettingsCubit, AppSettings>(
        buildWhen: (a, b) =>
            a.themeMode != b.themeMode || a.textSize != b.textSize,
        builder: (context, s) => MaterialApp(
          title: 'Dawa Today',
          debugShowCheckedModeBanner: false,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          theme: AppTheme.light(arabic: context.locale.languageCode == 'ar'),
          darkTheme: AppTheme.dark(arabic: context.locale.languageCode == 'ar'),
          themeMode: s.themeMode,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            final scale = (mq.textScaler.scale(1) * s.textSize.scale).clamp(
              .85,
              1.6,
            );
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: AppTheme.overlay(Theme.of(context).brightness),
              child: MediaQuery(
                data: mq.copyWith(textScaler: TextScaler.linear(scale)),
                // Re-key on language so every static .tr() string rebuilds.
                child: KeyedSubtree(
                  key: ValueKey(context.locale.languageCode),
                  child: child!,
                ),
              ),
            );
          },
          home: const _Root(),
        ),
      ),
    );
  }
}

/// Chooses between the intro and the app; swaps without a route change.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final onboarded = context.select<SettingsCubit, bool>(
      (c) => c.state.onboarded,
    );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: onboarded
          ? const AppShell(key: ValueKey('app'))
          : const OnboardingScreen(key: ValueKey('intro')),
    );
  }
}
