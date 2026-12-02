
import 'package:flutter/material.dart';
import 'models/expense.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final expense = Expense(
    title: 'Auto fare',
    amount: 85,
    category: 'Travel',
    date: '2026-11-02',
  );

  // Convert Expense object to Map.
  final expenseMap = expense.toMap();

  // Convert Map back to Expense object.
  final convertedExpense = Expense.fromMap(expenseMap);

  // Print both in Debug Console.
  print('Expense Map: $expenseMap');
  print('Converted Expense: ${convertedExpense.toMap()}');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Expense Tracker'),
        ),
        body: const Center(
          child: Text(
            'Check Debug Console',
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
