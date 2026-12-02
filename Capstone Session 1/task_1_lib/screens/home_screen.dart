import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/expense_item.dart';
import '../models/favorite_item.dart';
import 'add_expense_screen.dart';
import 'favorites_screen.dart';
import 'schema_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ExpenseItem> expenses = [];

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    final result =
        await DatabaseHelper.instance.getExpenses();

    if (!mounted) return;

    setState(() {
      expenses = result;
    });
  }

  Future<void> addToFavorites(ExpenseItem expense) async {
    if (expense.id == null) return;

    final favorite = FavoriteItem(
      expenseId: expense.id!,
      title: expense.title,
      amount: expense.amount,
      category: expense.category,
      savedOn: DateTime.now().toIso8601String(),
    );

    final result =
        await DatabaseHelper.instance.addFavorite(favorite);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == -1
              ? 'Already in favorites'
              : 'Added to favorites',
        ),
      ),
    );
  }

  Future<void> deleteExpense(int id) async {
    await DatabaseHelper.instance.deleteExpense(id);
    await loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.table_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SchemaScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: expenses.isEmpty
          ? const Center(child: Text('No expenses found'))
          : ListView.builder(
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final expense = expenses[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(expense.title),
                    subtitle: Text(
                      '${expense.category} • ₹${expense.amount}',
                    ),
                    leading: const Icon(Icons.currency_rupee),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            addToFavorites(expense);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            deleteExpense(expense.id!);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddExpenseScreen(),
            ),
          );

          if (result == true) {
            loadExpenses();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}