import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../shared/widgets/app_nav_bar.dart';
import '../shared/widgets/app_notice.dart';

import '../features/home/home_screen.dart';
import '../features/library/library_cubit.dart';
import '../features/saved/saved_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/tools/tools_screen.dart';
import '../core/util/haptics.dart';

/// Bottom-navigation shell. Tabs stay alive so scroll and state are kept.
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;

  /// True only while the "press back again" message is on screen.
  bool _exitArmed = false;

  void _onBack() {
    if (_tab != 0) return setState(() => _tab = 0);
    if (_exitArmed) {
      SystemNavigator.pop();
      return;
    }
    _exitArmed = true;
    showNotice(
      context,
      'Are you sure? Press back again to exit'.tr(),
    ).closed.then((_) => _exitArmed = false);
  }

  void _go(int i) {
    if (i != _tab) Haptics.tap();
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.select<LibraryCubit, int>(
      (c) => c.state.favorites.length,
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            HomeScreen(onOpenSaved: () => _go(1)),
            const SavedScreen(),
            const ToolsScreen(),
            const SettingsScreen(),
          ],
        ),
        bottomNavigationBar: AppNavBar(
          index: _tab,
          onChanged: _go,
          items: [
            NavItem(
              FontAwesomeIcons.house,
              FontAwesomeIcons.house,
              'Home'.tr(),
            ),
            NavItem(
              FontAwesomeIcons.heart,
              FontAwesomeIcons.solidHeart,
              'Saved'.tr(),
              badge: saved,
            ),
            NavItem(
              FontAwesomeIcons.wandMagicSparkles,
              FontAwesomeIcons.wandMagicSparkles,
              'Tools'.tr(),
            ),
            NavItem(
              FontAwesomeIcons.sliders,
              FontAwesomeIcons.sliders,
              'Settings'.tr(),
            ),
          ],
        ),
      ),
    );
  }
}
