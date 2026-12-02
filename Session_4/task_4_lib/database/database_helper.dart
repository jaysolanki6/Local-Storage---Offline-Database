
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  // Private constructor.
  DatabaseHelper._privateConstructor();

  // One shared instance.
  static final DatabaseHelper instance =
      DatabaseHelper._privateConstructor();

  Database? _database;

  // Open database only once.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final folder = await getDatabasesPath();
    final path = '$folder/expense_tracker.db';

    return await openDatabase(
      path,
      version: 1,

      // Create tables for a fresh database.
      onCreate: (db, version) async {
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
      },
    );
  }

  // Reset database (keeps the existing SchemaScreen reset button working).
  Future<void> resetDatabase() async {
    final currentDb = await database;

    // Save path before closing connection.
    final path = currentDb.path;

    await currentDb.close();

    // Clear the shared database instance.
    _database = null;

    // Delete old database.
    await deleteDatabase(path);

    // Open a fresh database.
    _database = await _openDatabase();
  }
}
