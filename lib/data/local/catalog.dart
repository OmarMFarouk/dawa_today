import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

/// Bundled offline drug catalogue: a prebuilt SQLite file (assets/data/
/// catalog_v1.db) copied once on first launch, so search works with no network
/// and without any CPU-heavy import.
class Catalog {
  Catalog._(this._db, this.version);
  Database _db;

  /// Installed catalogue version n, shown as 1.0.n. The bundled one is 1.0.0.
  int version;
  static String label(int v) => '1.0.$v';

  /// Catalogue ids start here so they never collide with live API ids.
  static const idBase = 10000000;
  static const _file = 'catalog_v1.db';
  static const bundledVersion = 0;
  static const _updateFile = 'catalog_update.db';

  static Future<Catalog> open() async {
    final dir = await getDatabasesPath();
    final update = File(join(dir, _updateFile));
    final verFile = File(join(dir, '$_updateFile.ver'));
    // A downloaded catalogue wins unless the app shipped newer data than it.
    if (await update.exists()) {
      final v = await verFile.exists()
          ? int.tryParse(await verFile.readAsString())
          : null;
      if (v != null && v > bundledVersion) {
        return Catalog._(await openDatabase(update.path, readOnly: true), v);
      }
      await update.delete();
    }
    final path = join(dir, _file);
    if (!await File(path).exists()) {
      // The asset is gzipped (5 MB instead of 28 MB in the app package); unpack once.
      final data = await rootBundle.load('assets/data/$_file.gz');
      final tmp = File('$path.tmp');
      await tmp.writeAsBytes(
        gzip.decode(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        ),
        flush: true,
      );
      await tmp.rename(path);
    }
    return Catalog._(await openDatabase(path, readOnly: true), bundledVersion);
  }

  /// Installs a downloaded catalogue (gzip bytes) and switches to it at once.
  /// Returns false, changing nothing, if the file does not look like a catalogue.
  Future<bool> install(List<int> gz, int newVersion) async {
    final dir = await getDatabasesPath();
    final tmp = File(join(dir, '$_updateFile.tmp'));
    await tmp.writeAsBytes(gzip.decode(gz), flush: true);
    final check = await openDatabase(tmp.path, readOnly: true);
    final n =
        Sqflite.firstIntValue(await check.rawQuery('SELECT COUNT(*) FROM catalog')) ?? 0;
    await check.close();
    if (n < 20000) {
      await tmp.delete();
      return false;
    }
    final target = join(dir, _updateFile);
    final old = _db;
    await tmp.rename(target);
    await File(join(dir, '$_updateFile.ver')).writeAsString('$newVersion');
    _db = await openDatabase(target, readOnly: true);
    version = newVersion;
    await old.close();
    return true;
  }

  /// Top matches for [query]: every word must appear, prefix matches first.
  Future<List<Product>> search(String query, {int limit = 100}) async {
    final words = norm(query).split(' ').where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final rows = await _db.query(
      'catalog',
      columns: ['data'],
      where: words.map((_) => 's LIKE ?').join(' AND '),
      whereArgs: [for (final w in words) '%$w%', '${words.first}%'],
      orderBy: 'CASE WHEN s LIKE ? THEN 0 ELSE 1 END, length(name)',
      limit: limit,
    ); // ponytail: ranking is prefix-then-short-name, no fuzzy
    return _decode(rows);
  }

  Future<List<Product>> byCode(String code) async {
    return _decode(
      await _db.query(
        'catalog',
        columns: ['data'],
        where: 'code = ?',
        whereArgs: [code],
      ),
    );
  }

  Future<List<Product>> byCategory(String category, {int limit = 100}) async {
    return _decode(
      await _db.query(
        'catalog',
        columns: ['data'],
        where: 'cat = ? COLLATE NOCASE',
        whereArgs: [category],
        orderBy: 'length(name)',
        limit: limit,
      ),
    );
  }

  /// Every drug with exactly this active ingredient and dosage form.
  Future<List<Product>> sameIngredient(String active, String form) async {
    final found = _decode(
      await _db.query(
        'catalog',
        columns: ['data'],
        where: 'lower(trim(active)) = ?',
        whereArgs: [active.trim().toLowerCase()],
      ),
    );
    final f = form.trim().toLowerCase();
    return [
      for (final p in found)
        if (p.form?.trim().toLowerCase() == f) p,
    ];
  }

  List<Product> _decode(List<Map<String, Object?>> rows) => [
    for (final r in rows)
      Product.fromMap(jsonDecode(r['data'] as String) as Map<String, dynamic>),
  ];

  /// Lowercases, folds Arabic letter variants and strips diacritics.
  static String norm(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[ً-ْـ]'), '')
      .replaceAll(RegExp('[آأإ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
