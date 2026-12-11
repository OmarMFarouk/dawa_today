import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/util/haptics.dart';
import '../../data/repos/settings_repository.dart';

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repo) : super(_repo.load()) {
    Haptics.enabled = state.haptics;
  }
  final SettingsRepository _repo;

  void _set(AppSettings s) {
    Haptics.enabled = s.haptics;
    emit(s);
    _repo.save(s);
  }

  void setTheme(ThemeMode m) => _set(state.copyWith(themeMode: m));
  void setTextSize(TextSize t) => _set(state.copyWith(textSize: t));
  void setHaptics(bool v) => _set(state.copyWith(haptics: v));
  void setDataSaver(bool v) => _set(state.copyWith(dataSaver: v));
  void setAutoCatalog(bool v) => _set(state.copyWith(autoCatalog: v));
  void setOnboarded(bool v) => _set(state.copyWith(onboarded: v));
}
