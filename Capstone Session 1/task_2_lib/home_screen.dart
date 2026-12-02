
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
  List<ExpenseItem> _expenses = [];

  // Saved expense IDs are stored in this Set.
  Set<int> _favoriteExpenseIds = {};

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Load expenses and saved favorite IDs from SQLite.
  Future<void> _loadData() async {
    final expenses = await DatabaseHelper.instance.getExpenses();
    final favorites = await DatabaseHelper.instance.getFavorites();

    final favoriteIds = favorites
        .map((favorite) => favorite.expenseId)
        .toSet();

    if (!mounted) return;

    setState(() {
      _expenses = expenses;
      _favoriteExpenseIds = favoriteIds;
      _isLoading = false;
    });
  }

  // Add or remove an expense from favorites.
  Future<void> _toggleFavorite(ExpenseItem expense) async {
    if (expense.id == null) return;

    final expenseId = expense.id!;

    if (_favoriteExpenseIds.contains(expenseId)) {
      await DatabaseHelper.instance.removeFavorite(expenseId);
    } else {
      final favorite = FavoriteItem(
        expenseId: expenseId,
        title: expense.title,
        amount: expense.amount,
        category: expense.category,
        savedOn: DateTime.now().toIso8601String(),
      );

      await DatabaseHelper.instance.addFavorite(favorite);
    }

    await _loadData();
  }

  Future<void> _addExpense() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddExpenseScreen(),
      ),
    );

    if (result == true) {
      await _loadData();
    }
  }

  Future<void> _deleteExpense(int id) async {
    await DatabaseHelper.instance.deleteExpense(id);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorites',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
              _loadData();
            },
          ),
          IconButton(
            icon: const Icon(Icons.table_chart),
            tooltip: 'Database Schema',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SchemaScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _expenses.isEmpty
              ? const Center(
                  child: Text(
                    'No expenses found. Add your first expense!',
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _expenses.length,
                    itemBuilder: (context, index) {
                      final expense = _expenses[index];

                      final isFavorite = expense.id != null &&
                          _favoriteExpenseIds.contains(expense.id);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: const Icon(Icons.receipt_long),
                          ),
                          title: Text(
                            expense.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '${expense.category} • ${expense.date}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '₹${expense.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              // Favorite star button.
                              IconButton(
                                tooltip: isFavorite
                                    ? 'Remove from favorites'
                                    : 'Add to favorites',
                                icon: Icon(
                                  isFavorite
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: isFavorite
                                      ? Colors.amber
                                      : null,
                                ),
                                onPressed: () {
                                  _toggleFavorite(expense);
                                },
                              ),

                              IconButton(
                                tooltip: 'Delete expense',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: expense.id == null
                                    ? null
                                    : () {
                                        _deleteExpense(expense.id!);
                                      },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        child: const Icon(Icons.add),
      ),
    );
  }
}
