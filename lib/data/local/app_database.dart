import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

/// Single local store: user data (favourites, recents, searches, scans) and
/// the offline cache (API payloads, fallback image URLs).
class AppDatabase {
  AppDatabase._(this.db);
  final Database db;

  static Future<AppDatabase> open() async {
    final path = join(await getDatabasesPath(), 'dawa_today.db');
    final db = await openDatabase(
      path,
      version: 2,
      onCreate: (db, _) => _createV2(db),
      onUpgrade: (db, from, _) async {
        if (from < 2) await _migrateV1(db);
      },
    );
    return AppDatabase._(db);
  }

  static Future<void> _createV2(Database db) async {
    final b = db.batch();
    b.execute(
      'CREATE TABLE favorites(id INTEGER PRIMARY KEY, data TEXT NOT NULL, added_at INTEGER NOT NULL)',
    );
    b.execute(
      'CREATE TABLE recents(id INTEGER PRIMARY KEY, data TEXT NOT NULL, viewed_at INTEGER NOT NULL)',
    );
    b.execute(
      'CREATE TABLE searches(term TEXT PRIMARY KEY, count INTEGER NOT NULL, last_at INTEGER NOT NULL)',
    );
    b.execute(
      'CREATE TABLE api_cache(key TEXT PRIMARY KEY, payload TEXT NOT NULL, fetched_at INTEGER NOT NULL)',
    );
    b.execute(
      'CREATE TABLE scans(id INTEGER PRIMARY KEY AUTOINCREMENT, image_path TEXT NOT NULL, drugs TEXT NOT NULL, scanned_at INTEGER NOT NULL)',
    );
    b.execute(
      'CREATE TABLE image_urls(name TEXT PRIMARY KEY, url TEXT NOT NULL)',
    );
    await b.commit(noResult: true);
  }

  /// v1 stored one column per field; v2 stores a JSON blob per row.
  static Future<void> _migrateV1(Database db) async {
    final old = await db.query('favorites');
    await db.execute('DROP TABLE favorites');
    await _createV2(db);
    final now = DateTime.now().millisecondsSinceEpoch;
    final b = db.batch();
    for (final row in old) {
      final p = Product.fromLegacyRow(row);
      b.insert('favorites', {
        'id': p.id,
        'data': encode(p.toMap()),
        'added_at': now,
      });
    }
    await b.commit(noResult: true);
  }

  /// Wipes cached API data (never user data).
  Future<void> clearCache() async {
    await db.delete('api_cache');
    await db.delete('image_urls');
  }

  static String encode(Object o) => jsonEncode(o);
  static dynamic decode(String s) => jsonDecode(s);
}
