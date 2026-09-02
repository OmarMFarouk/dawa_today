import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/drug_model.dart';

class AppDB {
  static final AppDB instance = AppDB();
  static Database? _database;
  static List<Product> favoritesList = [];

  static Future<void> init() async {
    await instance.database;
    await instance.getFavorites();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dawa_today.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY';
    const textType = 'TEXT';
    const realType = 'REAL';
    const boolType = 'INTEGER';

    await db.execute('''
      CREATE TABLE favorites (
        id $idType,
        name $textType,
        nameAr $textType,
        code $textType,
        category $textType,
        form $textType,
        active $textType,
        uses $textType,
        description $textType,
        price $realType,
        oldPrice $realType,
        dateCreated $textType,
        dateModified $textType,
        image $textType,
        company $textType,
        shortage $boolType
      )
    ''');
  }

  // Add favorite
  Future<void> addFavorite(Product product) async {
    final db = await instance.database;
    await db.insert(
      'favorites',
      product.toJson(product),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await refreshFavorites();
  }

  // Get all favorites
  Future<List<Product>> getFavorites() async {
    final db = await instance.database;
    final result = await db.query('favorites', orderBy: 'name ASC');
    return favoritesList = result.map((map) => Product.fromJson(map)).toList();
  }

  Future<void> refreshFavorites() async {
    favoritesList = await getFavorites();
  }

  // Get favorite by ID
  Future<Product?> getFavorite(int id) async {
    final db = await instance.database;
    final maps = await db.query('favorites', where: 'id = ?', whereArgs: [id]);

    if (maps.isNotEmpty) {
      return Product.fromJson(maps.first);
    }
    return null;
  }

  // Check if product is favorite
  Future<bool> isFavorite(int id) async {
    final db = await instance.database;
    final result = await db.query(
      'favorites',
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty;
  }

  // Delete favorite
  Future<void> deleteFavorite(int id) async {
    final db = await instance.database;
    await db.rawDelete('DELETE FROM favorites WHERE id = ?', [id]);
    await refreshFavorites();
  }

  // Delete all favorites
  Future<void> deleteAllFavorites() async {
    final db = await instance.database;
    await db.delete('favorites');
  }

  // Get favorites count
  Future<int> getFavoritesCount() async {
    final db = await instance.database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM favorites');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Close database
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}

// Simplified AppDatabase class for easy usage
class AppDatabase {
  static final _db = AppDB.instance;
  static List<Product> favoritesList = [];

  // Initialize (call this in main.dart)
  static Future<void> init() async {
    await _db.database; // Initialize database
    await fetchFavorites();
  }

  // Add favorite
  static Future<bool> addFavorite(Product product) async {
    try {
      await _db.addFavorite(product);
      await fetchFavorites();
      return true;
    } catch (e) {
      print("Error adding favorite: $e");
      return false;
    }
  }

  // Fetch all favorites
  static Future<void> fetchFavorites() async {
    try {
      favoritesList = await _db.getFavorites();
    } catch (e) {
      print("Error fetching favorites: $e");
      favoritesList = [];
    }
  }

  // Delete favorite
  static Future<void> deleteFavorite(int productId) async {
    await _db.deleteFavorite(productId);
    await fetchFavorites();
  }

  // Check if favorite
  static Future<bool> isFavorite(int productId) async {
    return await _db.isFavorite(productId);
  }

  // Get favorites count
  static Future<int> getCount() async {
    return await _db.getFavoritesCount();
  }
}
