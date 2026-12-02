
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'database/database_helper.dart';

class SchemaScreen extends StatefulWidget {
  const SchemaScreen({super.key});

  @override
  State<SchemaScreen> createState() => _SchemaScreenState();
}

class _SchemaScreenState extends State<SchemaScreen> {
  late Future<List<Map<String, dynamic>>> schemaFuture;
  bool isResetting = false;

  @override
  void initState() {
    super.initState();
    schemaFuture = loadSchema();
  }

  Future<List<Map<String, dynamic>>> loadSchema() async {
    final db = await DatabaseHelper.instance.database;

    final tables = await db.rawQuery('''
      SELECT name
      FROM sqlite_master
      WHERE type = 'table'
      AND name NOT LIKE 'sqlite_%'
      ORDER BY name
    ''');

    final List<Map<String, dynamic>> result = [];

    for (final table in tables) {
      final tableName = table['name'] as String;

      final columns = await db.rawQuery(
        'PRAGMA table_info("$tableName")',
      );

      final rowCount = Sqflite.firstIntValue(
            await db.rawQuery(
              'SELECT COUNT(*) FROM "$tableName"',
            ),
          ) ??
          0;

      result.add({
        'tableName': tableName,
        'columns': columns,
        'rowCount': rowCount,
      });
    }

    return result;
  }

  Future<void> resetDatabase() async {
    if (isResetting) return;

    setState(() {
      isResetting = true;
    });

    try {
      await DatabaseHelper.instance.resetDatabase();

      if (!mounted) return;

      setState(() {
        schemaFuture = loadSchema();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Database reset successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reset failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isResetting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Schema'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Reset database',
            onPressed: isResetting ? null : resetDatabase,
            icon: isResetting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: schemaFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final tables = snapshot.data ?? [];

          if (tables.isEmpty) {
            return const Center(
              child: Text('No tables found'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tables.length,
            itemBuilder: (context, index) {
              final table = tables[index];

              final tableName = table['tableName'] as String;
              final columns =
                  table['columns'] as List<Map<String, dynamic>>;
              final rowCount = table['rowCount'] as int;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.table_chart,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              tableName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rows: $rowCount',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                      const Divider(height: 24),
                      ...columns.map((column) {
                        final columnName = column['name'];
                        final columnType = column['type'];

                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 5,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.circle,
                                size: 7,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '$columnName ($columnType)',
                                style: const TextStyle(
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
