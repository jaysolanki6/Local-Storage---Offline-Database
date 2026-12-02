
import 'package:flutter/material.dart';
import 'database/database_helper.dart';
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
  String status = 'Opening database...';
  String databasePath = '';

  @override
  void initState() {
    super.initState();
    openExpenseDatabase();
  }

  Future<void> openExpenseDatabase() async {
    try {
      final db = await DatabaseHelper.instance.database;

      if (!mounted) return;

      setState(() {
        status = 'Database ready';
        databasePath = db.path;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        status = 'Database error: $e';
      });
    }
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
                    onPressed: databasePath.isEmpty
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SchemaScreen(),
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
