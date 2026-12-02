
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/expense_item.dart';
import '../models/favorite_item.dart';

class DatabaseHelper {
  DatabaseHelper._privateConstructor();

  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'expense_tracker.db');

    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE
      )
    ''');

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

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 3) {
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

    if (oldVersion < 4) {
      await db.execute('''
        ALTER TABLE expenses
        ADD COLUMN synced INTEGER NOT NULL DEFAULT 0
      ''');

      await db.execute('''
        ALTER TABLE expenses
        ADD COLUMN updated_at TEXT
      ''');
    }
  }

  // INSERT EXPENSE
  Future<int> addExpense(ExpenseItem expense) async {
    final db = await database;
    final data = expense.toMap();

    data.remove('id');
    data['synced'] = 0;
    data['updated_at'] = DateTime.now().toIso8601String();

    return await db.insert('expenses', data);
  }

  // UPDATE EXPENSE
  Future<int> updateExpense(ExpenseItem expense) async {
    final db = await database;

    if (expense.id == null) {
      throw ArgumentError('Expense ID is required for update');
    }

    final data = expense.toMap();

    data.remove('id');
    data['synced'] = 0;
    data['updated_at'] = DateTime.now().toIso8601String();

    return await db.update(
      'expenses',
      data,
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  // GET ALL EXPENSES
  Future<List<ExpenseItem>> getExpenses() async {
    final db = await database;

    final result = await db.query(
      'expenses',
      orderBy: 'id DESC',
    );

    return result.map((map) => ExpenseItem.fromMap(map)).toList();
  }

  // COUNT PENDING SYNC ROWS
  Future<int> getPendingSyncCount() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM expenses WHERE synced = ?',
      [0],
    );

    return Sqflite.firstIntValue(result) ?? 0;
  }

  // SIMULATE SYNC
  Future<int> simulateSync() async {
    final db = await database;

    return await db.update(
      'expenses',
      {'synced': 1},
      where: 'synced = ?',
      whereArgs: [0],
    );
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
      conflictAlgorithm: ConflictAlgorithm.replace,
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

    return result.map((map) => FavoriteItem.fromMap(map)).toList();
  }

  // GET TABLE NAMES
  Future<List<String>> getTableNames() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name NOT LIKE 'sqlite_%'
    ''');

    return result.map((row) => row['name'] as String).toList();
  }
}
