import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class SchemaScreen extends StatefulWidget {
  const SchemaScreen({super.key});

  @override
  State<SchemaScreen> createState() => _SchemaScreenState();
}

class _SchemaScreenState extends State<SchemaScreen> {
  List<String> tables = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadTables();
  }

  Future<void> loadTables() async {
    final result =
        await DatabaseHelper.instance.getTableNames();

    if (!mounted) return;

    setState(() {
      tables = result;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Schema'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tables.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.table_chart),
                    title: Text(tables[index]),
                    subtitle: const Text('SQLite Table'),
                  ),
                );
              },
            ),
    );
  }
}