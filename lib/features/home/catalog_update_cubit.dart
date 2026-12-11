import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/local/catalog.dart';
import '../settings/settings_cubit.dart';

const _base = 'https://barmajha.com/projects/dawa-today/data/';

/// What the barmajha cron published (version.json).
class CatalogMeta {
  const CatalogMeta(this.version, this.size, this.changed, this.added);
  factory CatalogMeta.fromJson(Map<String, dynamic> j) => CatalogMeta(
    j['version'] as int,
    (j['size'] as num?)?.toInt() ?? 0,
    (j['changed'] as num?)?.toInt() ?? 0,
    (j['added'] as num?)?.toInt() ?? 0,
  );
  final int version, size, changed, added;
  String get label => Catalog.label(version);
  String get mb => (size / 1048576).toStringAsFixed(1);
}

class CatalogUpdateState {
  const CatalogUpdateState({this.available, this.progress, this.failed = false});
  final CatalogMeta? available;

  /// 0..1 while downloading, null otherwise.
  final double? progress;
  final bool failed;
  bool get downloading => progress != null;
}

enum CheckResult { upToDate, available, failed }

/// Watches the published catalogue version. Nothing downloads unless the user
/// taps Download or switches on auto-download.
class CatalogUpdateCubit extends Cubit<CatalogUpdateState> {
  CatalogUpdateCubit(this._prefs, this._catalog, this._settings, this._http)
    : super(const CatalogUpdateState());
  final SharedPreferences _prefs;
  final Catalog _catalog;
  final SettingsCubit _settings;
  final http.Client _http;

  int get installed => _catalog.version;

  /// Looks for a newer catalogue. Automatic calls run at most once a day.
  Future<CheckResult> check({bool manual = false}) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (!manual && _prefs.getString('catalog_checked') == today) {
      return CheckResult.upToDate;
    }
    try {
      final res = await _http
          .get(Uri.parse('${_base}version.json'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return CheckResult.failed;
      final meta = CatalogMeta.fromJson(
        jsonDecode(res.body) as Map<String, dynamic>,
      );
      await _prefs.setString('catalog_checked', today);
      final skipped = _prefs.getInt('catalog_skipped') ?? -1;
      if (meta.version <= installed || (!manual && meta.version == skipped)) {
        emit(const CatalogUpdateState());
        return CheckResult.upToDate;
      }
      emit(CatalogUpdateState(available: meta));
      if (_settings.state.autoCatalog) unawaited(download());
      return CheckResult.available;
    } catch (_) {
      return CheckResult.failed;
    }
  }

  /// Downloads and installs the available catalogue; returns whether it worked.
  Future<bool> download() async {
    final meta = state.available;
    if (meta == null || state.downloading) return false;
    emit(CatalogUpdateState(available: meta, progress: 0));
    try {
      final req = http.Request('GET', Uri.parse('${_base}catalog.db.gz'));
      final res = await _http.send(req).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw Exception('http ${res.statusCode}');
      final total = res.contentLength ?? meta.size;
      final bytes = <int>[];
      await for (final chunk in res.stream) {
        bytes.addAll(chunk);
        if (total > 0) {
          emit(
            CatalogUpdateState(
              available: meta,
              progress: (bytes.length / total).clamp(0.0, 1.0),
            ),
          );
        }
      }
      if (!await _catalog.install(bytes, meta.version)) throw Exception('bad');
      emit(const CatalogUpdateState());
      return true;
    } catch (_) {
      emit(CatalogUpdateState(available: meta, failed: true));
      return false;
    }
  }

  /// Hides this version; a newer one will show again.
  Future<void> skip() async {
    final v = state.available?.version;
    if (v == null) return;
    await _prefs.setInt('catalog_skipped', v);
    emit(const CatalogUpdateState());
  }
}
