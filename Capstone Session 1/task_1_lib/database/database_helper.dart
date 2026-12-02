import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/expense_item.dart';
import '../models/favorite_item.dart';

class DatabaseHelper {
  static final DatabaseHelper instance =
      DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('expense_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Create all tables for a new database
  Future<void> _createDB(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await _createFavoritesTable(db);
  }

  // Create favorites table
  Future<void> _createFavoritesTable(Database db) async {
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        expense_id INTEGER NOT NULL UNIQUE,
        title TEXT,
        amount REAL,
        category TEXT,
        saved_on TEXT
      )
    ''');
  }

  // Database migration
  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 3) {
      await _createFavoritesTable(db);
    }
  }

  // ADD EXPENSE
  Future<int> addExpense(ExpenseItem expense) async {
    final db = await database;

    return await db.insert(
      'expenses',
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // GET ALL EXPENSES
  Future<List<ExpenseItem>> getExpenses() async {
    final db = await database;

    final result = await db.query(
      'expenses',
      orderBy: 'id DESC',
    );

    return result.map((e) => ExpenseItem.fromMap(e)).toList();
  }

  // DELETE EXPENSE
  Future<int> deleteExpense(int id) async {
    final db = await database;

    return await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ADD FAVORITE
  Future<int> addFavorite(FavoriteItem favorite) async {
    final db = await database;

    return await db.insert(
      'favorites',
      favorite.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // REMOVE FAVORITE
  Future<int> removeFavorite(int expenseId) async {
    final db = await database;

    return await db.delete(
      'favorites',
      where: 'expense_id = ?',
      whereArgs: [expenseId],
    );
  }

  // GET FAVORITES
  Future<List<FavoriteItem>> getFavorites() async {
    final db = await database;

    final result = await db.query(
      'favorites',
      orderBy: 'id DESC',
    );

    return result
        .map((e) => FavoriteItem.fromMap(e))
        .toList();
  }

  // GET DATABASE TABLE NAMES
  Future<List<String>> getTableNames() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name NOT LIKE 'sqlite_%'
      ORDER BY name
    ''');

    return result.map((e) => e['name'] as String).toList();
  }
}