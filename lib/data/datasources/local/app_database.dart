import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('db.sqlite');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        mrp REAL NOT NULL,
        price REAL,
        productImage TEXT,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        cachedPage INTEGER,
        syncStatus INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER NOT NULL,
        action TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cache_metadata (
        page INTEGER PRIMARY KEY,
        last_fetched_at INTEGER NOT NULL
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE products ADD COLUMN syncStatus INTEGER NOT NULL DEFAULT 0');
      await db.execute('''
        CREATE TABLE cache_metadata (
          page INTEGER PRIMARY KEY,
          last_fetched_at INTEGER NOT NULL
        )
      ''');
    }
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
