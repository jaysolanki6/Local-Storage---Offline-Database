
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'schema_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const DatabaseScreen(),
    );
  }
}

class DatabaseScreen extends StatefulWidget {
  const DatabaseScreen({super.key});

  @override
  State<DatabaseScreen> createState() => _DatabaseScreenState();
}

class _DatabaseScreenState extends State<DatabaseScreen> {
  Database? db;

  String status = 'Opening database...';
  String databasePath = '';

  @override
  void initState() {
    super.initState();
    openExpenseDatabase();
  }

  Future<void> openExpenseDatabase() async {
    try {
      final folder = await getDatabasesPath();
      final path = '$folder/expense_tracker.db';

      db = await openDatabase(
        path,

        // Version 3: Add note column.
        version: 3,

        // Fresh installation.
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE IF NOT EXISTS expenses (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              amount REAL NOT NULL,
              category TEXT NOT NULL,
              date TEXT NOT NULL,
              note TEXT
            )
          ''');

          await database.execute('''
            CREATE TABLE IF NOT EXISTS categories (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL UNIQUE
            )
          ''');
        },

        // Existing database upgrade.
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await database.execute('''
              CREATE TABLE IF NOT EXISTS categories (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL UNIQUE
              )
            ''');
          }

          if (oldVersion < 3) {
            await database.execute(
              'ALTER TABLE expenses ADD COLUMN note TEXT',
            );
          }
        },
      );

      if (!mounted) return;

      setState(() {
        status = 'Database ready';
        databasePath = db!.path;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        status = 'Database error: $e';
      });
    }
  }

  @override
  void dispose() {
    db?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.storage,
                    size: 65,
                    color: Colors.blue,
                  ),

                  const SizedBox(height: 20),

                  Text(
                    status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Database Path:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  SelectableText(
                    databasePath.isEmpty
                        ? 'Waiting...'
                        : databasePath,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton.icon(
                    onPressed: db == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    SchemaScreen(database: db!),
                              ),
                            );
                          },
                    icon: const Icon(Icons.table_chart),
                    label: const Text('View Database Schema'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
