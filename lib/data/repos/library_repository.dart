import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import '../local/app_database.dart';
import '../models/product.dart';
import '../models/scan_record.dart';

/// Everything the user accumulates on the device: saved drugs, recently viewed
/// drugs, search history and prescription scans.
class LibraryRepository {
  LibraryRepository(this._db, SharedPreferences prefs) {
    _importLegacySearches(prefs);
  }
  final AppDatabase _db;
  static const maxRecents = 20;

  // ── Saved ─────────────────────────────────────────────────────────────────

  Future<List<Product>> favorites() async {
    final rows = await _db.db.query('favorites', orderBy: 'added_at DESC');
    return rows.map(_product).toList();
  }

  Future<void> addFavorite(Product p) => _db.db.insert('favorites', {
    'id': p.id,
    'data': AppDatabase.encode(p.toMap()),
    'added_at': DateTime.now().millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> removeFavorite(int id) =>
      _db.db.delete('favorites', where: 'id = ?', whereArgs: [id]);

  Future<void> clearFavorites() => _db.db.delete('favorites');

  // ── Recently viewed ───────────────────────────────────────────────────────

  Future<List<Product>> recents() async {
    final rows = await _db.db.query('recents', orderBy: 'viewed_at DESC');
    return rows.map(_product).toList();
  }

  Future<void> pushRecent(Product p) async {
    await _db.db.insert('recents', {
      'id': p.id,
      'data': AppDatabase.encode(p.toMap()),
      'viewed_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await _db.db.rawDelete(
      'DELETE FROM recents WHERE id NOT IN '
      '(SELECT id FROM recents ORDER BY viewed_at DESC LIMIT $maxRecents)',
    );
  }

  Future<void> clearRecents() => _db.db.delete('recents');

  // ── Search history ────────────────────────────────────────────────────────

  Future<void> recordSearch(String term) async {
    final t = term.trim().toLowerCase();
    if (t.length < 2) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final updated = await _db.db.rawUpdate(
      'UPDATE searches SET count = count + 1, last_at = ? WHERE term = ?',
      [now, t],
    );
    if (updated == 0) {
      await _db.db.insert('searches', {'term': t, 'count': 1, 'last_at': now});
    }
  }

  Future<List<String>> recentSearches({int limit = 8}) async {
    final rows = await _db.db.query(
      'searches',
      orderBy: 'last_at DESC',
      limit: limit,
    );
    return [for (final r in rows) r['term'] as String];
  }

  /// Terms searched at least twice, most-used first.
  Future<List<String>> frequentSearches({int limit = 6}) async {
    final rows = await _db.db.query(
      'searches',
      where: 'count >= 2',
      orderBy: 'count DESC, last_at DESC',
      limit: limit,
    );
    return [for (final r in rows) r['term'] as String];
  }

  Future<void> removeSearch(String term) =>
      _db.db.delete('searches', where: 'term = ?', whereArgs: [term]);

  Future<void> clearSearches() => _db.db.delete('searches');

  // ── Prescription scans ────────────────────────────────────────────────────

  Future<List<ScanRecord>> scans() async {
    final rows = await _db.db.query('scans', orderBy: 'scanned_at DESC');
    return rows.map((r) {
      final drugs = AppDatabase.decode(r['drugs'] as String) as List;
      return ScanRecord(
        id: r['id'] as int,
        imagePath: r['image_path'] as String,
        scannedAt: DateTime.fromMillisecondsSinceEpoch(r['scanned_at'] as int),
        drugs: [
          for (final m in drugs) Product.fromMap(Map<String, dynamic>.from(m)),
        ],
      );
    }).toList();
  }

  Future<ScanRecord> addScan(ScanRecord s) async {
    final id = await _db.db.insert('scans', {
      'image_path': s.imagePath,
      'drugs': _drugsJson(s.drugs),
      'scanned_at': s.scannedAt.millisecondsSinceEpoch,
    });
    return s.copyWith(id: id);
  }

  Future<void> updateScanDrugs(int id, List<Product> drugs) => _db.db.update(
    'scans',
    {'drugs': _drugsJson(drugs)},
    where: 'id = ?',
    whereArgs: [id],
  );

  Future<void> deleteScan(ScanRecord s) async {
    await _db.db.delete('scans', where: 'id = ?', whereArgs: [s.id]);
    await _deleteFile(s.imagePath);
  }

  Future<void> clearScans() async {
    for (final s in await scans()) {
      await _deleteFile(s.imagePath);
    }
    await _db.db.delete('scans');
  }

  // ── internals ─────────────────────────────────────────────────────────────

  Product _product(Map<String, Object?> r) => Product.fromMap(
    Map<String, dynamic>.from(AppDatabase.decode(r['data'] as String)),
  );

  String _drugsJson(List<Product> d) =>
      AppDatabase.encode([for (final p in d) p.toMap()]);

  Future<void> _deleteFile(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  /// v1 kept search terms in SharedPreferences; fold them into the table once.
  Future<void> _importLegacySearches(SharedPreferences prefs) async {
    final old = prefs.getStringList('searches');
    if (old == null) return;
    for (final t in old) {
      await recordSearch(t);
    }
    await prefs.remove('searches');
  }
}
