import 'dart:async';

import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import '../local/app_database.dart';
import '../local/catalog.dart';
import '../models/product.dart';
import '../remote/drugs_api.dart';

enum DataSource { cache, network, cacheOffline }

class Cached<T> {
  const Cached(this.value, this.source);
  final T value;
  final DataSource source;
  bool get isStale => source != DataSource.network;
}

/// Stale-while-revalidate access to drug data: cached rows are emitted at once,
/// then replaced by fresh network data when it arrives. Works fully offline for
/// anything fetched before.
class DrugRepository {
  DrugRepository(this._api, this._db, this._catalog);
  final Catalog _catalog;
  final DrugsApi _api;
  final AppDatabase _db;

  final _imageMemo = <String, Future<String?>>{};

  Stream<Cached<List<Product>>> search(String query) => _swr(
    's:${_norm(query)}',
    () => _api.search(query.trim()),
    () => _catalog.search(query),
  );

  Stream<Cached<List<Product>>> alternatives(String category) => _swr(
    'a:${_norm(category)}',
    () => _api.alternatives(category.toLowerCase()),
    () => _catalog.byCategory(category),
  );

  /// Drugs that can plausibly stand in: same ingredient, same form. Offline
  /// and instant. Empty when either is unknown, rather than guessing.
  Future<List<Product>> sameIngredient(Product p) async {
    final active = p.active?.trim() ?? '', form = p.form?.trim() ?? '';
    if (active.isEmpty || form.isEmpty) return const [];
    return _catalog.sameIngredient(active, form);
  }

  /// Re-fetches one drug (by id) so saved prices stay current.
  Future<Product?> refresh(int id) async {
    final list = await _api.search('$id');
    return list.where((p) => p.id == id).firstOrNull;
  }

  /// Box photo for a product with no API image; memoised + persisted.
  Future<String?> fallbackImage(Product p) {
    final key = _norm(p.displayName);
    return _imageMemo.putIfAbsent(key, () async {
      final rows = await _db.db.query(
        'image_urls',
        where: 'name = ?',
        whereArgs: [key],
      );
      if (rows.isNotEmpty) return rows.first['url'] as String;
      final url = await _api.fallbackImage(p.displayName);
      if (url != null) {
        await _db.db.insert('image_urls', {'name': key, 'url': url});
      } else {
        _imageMemo.remove(key); // allow a retry later
      }
      return url;
    });
  }

  /// Drops cache rows older than [maxAge].
  Future<void> prune({Duration maxAge = const Duration(days: 30)}) =>
      _db.db.delete(
        'api_cache',
        where: 'fetched_at < ?',
        whereArgs: [DateTime.now().subtract(maxAge).millisecondsSinceEpoch],
      );

  Future<void> clearCache() async {
    _imageMemo.clear();
    await _db.clearCache();
  }

  // ── internals ─────────────────────────────────────────────────────────────

  Stream<Cached<List<Product>>> _swr(
    String key,
    Future<List<Product>> Function() fetch,
    Future<List<Product>> Function() local,
  ) async* {
    final cached = await _read(key);
    if (cached != null) yield Cached(cached, DataSource.cache);
    try {
      final fresh = await fetch();
      if (fresh.isEmpty) {
        // The live search also returns nothing when it is down; try offline.
        final offline = await local();
        if (offline.isNotEmpty) {
          yield Cached(offline, DataSource.cacheOffline);
          return;
        }
      }
      await _write(key, fresh);
      yield Cached(fresh, DataSource.network);
    } on ApiException {
      // Live search down or empty: answer from the bundled catalogue.
      final offline = await local();
      if (offline.isNotEmpty) {
        yield Cached(offline, DataSource.cacheOffline);
      } else if (cached != null) {
        yield Cached(cached, DataSource.cacheOffline);
      } else {
        rethrow;
      }
    }
  }

  Future<List<Product>?> _read(String key) async {
    final rows = await _db.db.query(
      'api_cache',
      where: 'key = ?',
      whereArgs: [key],
    );
    if (rows.isEmpty) return null;
    final list = AppDatabase.decode(rows.first['payload'] as String) as List;
    return [
      for (final m in list) Product.fromMap(Map<String, dynamic>.from(m)),
    ];
  }

  Future<void> _write(String key, List<Product> items) =>
      _db.db.insert('api_cache', {
        'key': key,
        'payload': AppDatabase.encode([for (final p in items) p.toMap()]),
        'fetched_at': DateTime.now().millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  static String _norm(String s) => s.trim().toLowerCase();
}
