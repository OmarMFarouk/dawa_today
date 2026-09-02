import 'package:dawa_today/src/app_colors.dart';
import 'package:dawa_today/src/app_shared.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:dawa_today/src/app_db.dart';

class AppPresets {
  static late String appVersion;
  static init() async {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.primary,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarDividerColor: AppColors.primary,
      ),
    );
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    await AppShared.initPrefs();
    await getAppVersion();
    await AppDB.init();
    // await initializeDateFormatting('ar_EG', null);
    // Intl.defaultLocale = 'ar_EG';
  }

  static Future<void> getAppVersion() async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    appVersion = packageInfo.version;
  }
}
