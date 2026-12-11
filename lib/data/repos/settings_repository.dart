import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TextSize {
  small('Small', 0.92),
  medium('Default', 1.0),
  large('Large', 1.15);

  const TextSize(this.label, this.scale);
  final String label;
  final double scale;
  String get title => label.tr();
}

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.textSize = TextSize.medium,
    this.haptics = true,
    this.dataSaver = false,
    this.onboarded = false,
    this.autoCatalog = false,
  });

  final ThemeMode themeMode;
  final TextSize textSize;
  final bool haptics;
  final bool dataSaver;
  final bool onboarded;
  final bool autoCatalog;

  AppSettings copyWith({
    ThemeMode? themeMode,
    TextSize? textSize,
    bool? haptics,
    bool? dataSaver,
    bool? onboarded,
    bool? autoCatalog,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    textSize: textSize ?? this.textSize,
    haptics: haptics ?? this.haptics,
    dataSaver: dataSaver ?? this.dataSaver,
    onboarded: onboarded ?? this.onboarded,
    autoCatalog: autoCatalog ?? this.autoCatalog,
  );
}

class SettingsRepository {
  SettingsRepository(this._p);
  final SharedPreferences _p;

  AppSettings load() => AppSettings(
    themeMode: ThemeMode.values.byName(_p.getString('theme') ?? 'system'),
    textSize: TextSize.values.byName(_p.getString('textSize') ?? 'medium'),
    haptics: _p.getBool('haptics') ?? true,
    dataSaver: _p.getBool('dataSaver') ?? false,
    onboarded: _p.getBool('onboarded') ?? false,
    autoCatalog: _p.getBool('autoCatalog') ?? false,
  );

  Future<void> save(AppSettings s) async {
    await _p.setString('theme', s.themeMode.name);
    await _p.setString('textSize', s.textSize.name);
    await _p.setBool('haptics', s.haptics);
    await _p.setBool('dataSaver', s.dataSaver);
    await _p.setBool('onboarded', s.onboarded);
    await _p.setBool('autoCatalog', s.autoCatalog);
  }
}
