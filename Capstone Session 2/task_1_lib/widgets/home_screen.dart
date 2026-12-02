    
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/expense_item.dart';
import '../models/favorite_item.dart';
import '../widgets/empty_state.dart';

import 'add_expense_screen.dart';
import 'saved_expenses_screen.dart';
import 'schema_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ExpenseItem> _expenses = [];

  Set<int> _favoriteExpenseIds = {};

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Load expenses and favorite IDs.
  Future<void> _loadData() async {
    final expenses =
        await DatabaseHelper.instance.getExpenses();

    final favorites =
        await DatabaseHelper.instance.getFavorites();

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

  // Calculate total expenses.
  double get _totalAmount {
    return _expenses.fold(
      0.0,
      (total, expense) => total + expense.amount,
    );
  }

  // Format date.
  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return date;

    final day = parsedDate.day.toString().padLeft(2, '0');
    final month = parsedDate.month.toString().padLeft(2, '0');
    final year = parsedDate.year;

    return '$day/$month/$year';
  }

  // Add or remove favorite.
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

  // Open Add Expense screen.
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

  // Open Saved Expenses screen.
  Future<void> _openSavedExpenses() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SavedExpensesScreen(),
      ),
    );

    await _loadData();
  }

  // Delete expense.
  Future<void> _deleteExpense(int id) async {
    await DatabaseHelper.instance.removeFavorite(id);

    await DatabaseHelper.instance.deleteExpense(id);

    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.star),
            tooltip: 'Saved Expenses',
            onPressed: _openSavedExpenses,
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
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                // Total expense header.
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Expenses',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '₹${_totalAmount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text('${_expenses.length} expenses'),
                    ],
                  ),
                ),

                // Expense list or EmptyState.
                Expanded(
                  child: _expenses.isEmpty
                      ? EmptyState(
                          icon: Icons.receipt_long,
                          message: 'No expenses found',
                          buttonLabel: 'Add expense',
                          onButtonPressed: _addExpense,
                        )
                      : RefreshIndicator(
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            itemCount: _expenses.length,
                            itemBuilder: (context, index) {
                              final expense = _expenses[index];

                              final isFavorite =
                                  expense.id != null &&
                                  _favoriteExpenseIds
                                      .contains(expense.id);

                              return Card(
                                margin: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                child: ListTile(
                                  leading: const CircleAvatar(
                                    child: Icon(
                                      Icons.receipt_long,
                                    ),
                                  ),

                                  title: Text(
                                    expense.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  subtitle: Text(
                                    '${expense.category} • '
                                    '${_formatDate(expense.date)}',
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

                                      IconButton(
                                        tooltip: isFavorite
                                            ? 'Remove Favorite'
                                            : 'Add Favorite',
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
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        onPressed: expense.id == null
                                            ? null
                                            : () {
                                                _deleteExpense(
                                                  expense.id!,
                                                );
                                              },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addExpense,
        child: const Icon(Icons.add),
      ),
    );
  }
}
