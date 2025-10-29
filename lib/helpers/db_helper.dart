import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:storex/models/product.dart';

class DBHelper {
  static const _dbName = 'storex.db'; // changed from storekeeper.db
  static const _dbVersion = 1;
  static const table = 'products';

  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, _dbName);
    _database = await openDatabase(path, version: _dbVersion, onCreate: _onCreate);
    return _database!;
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        imagePath TEXT,
        category TEXT
      )
    ''');
  }

  Future<int> insertProduct(Product p) async {
    final db = await database;
    return await db.insert(table, p.toMap());
  }

  Future<List<Product>> fetchProducts() async {
    final db = await database;
    final rows = await db.query(table, orderBy: 'id DESC');
    return rows.map((r) => Product.fromMap(r)).toList();
  }

  Future<int> updateProduct(Product p) async {
    final db = await database;
    return await db.update(table, p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Product>> fetchProductsByCategory(String category) async {
    final db = await database;
    final rows = await db.query(
      table,
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'id DESC',
    );
    return rows.map((r) => Product.fromMap(r)).toList();
  }

  // Save image file permanently to app documents directory and return new path
  Future<String> saveImageFile(File file, String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    final destPath = p.join(dir.path, filename);
    final newFile = await file.copy(destPath);
    return newFile.path;
  }
}
