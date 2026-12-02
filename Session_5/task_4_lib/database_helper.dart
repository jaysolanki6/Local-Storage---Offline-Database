
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('expense_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final folder = await getDatabasesPath();
    final path = join(folder, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');
  }

  // Insert expense into database
  Future<int> insertExpense(Expense e) async {
    final db = await database;

    return await db.insert(
      'expenses',
      e.toMap(),
    );
  }

  // Get all expenses or filter by category
  Future<List<Expense>> getExpenses({String? category}) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: category == null ? null : 'category = ?',
      whereArgs: category == null ? null : [category],
      orderBy: 'id DESC',
    );

    return maps.map((map) => Expense.fromMap(map)).toList();
  }

  // Add expense (existing method compatibility)
  Future<int> addExpense(Expense expense) async {
    return await insertExpense(expense);
  }

  // Reset database
  Future<void> resetDatabase() async {
    final db = await database;
    final path = db.path;

    await db.close();
    _database = null;

    await deleteDatabase(path);
    _database = await _initDB('expense_tracker.db');
  }
}
