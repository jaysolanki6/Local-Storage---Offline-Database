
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

  int _pendingSyncCount = 0;

  bool _loading = true;
  bool _isSyncing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  // ONE METHOD FOR ALL HOME DATA LOADING
  Future<void> _refresh() async {
    try {
      final expenses =
          await DatabaseHelper.instance.getExpenses();

      final favorites =
          await DatabaseHelper.instance.getFavorites();

      final pendingCount =
          await DatabaseHelper.instance.getPendingSyncCount();

      final favoriteIds = favorites
          .map((favorite) => favorite.expenseId)
          .toSet();

      for (final expense in expenses) {
        print('Expense ID: ${expense.id}');
        print('Synced: ${expense.synced}');
        print('Updated At: ${expense.updatedAt}');
        print('-------------------------');
      }

      if (!mounted) return;

      setState(() {
        _expenses = expenses;
        _favoriteExpenseIds = favoriteIds;
        _pendingSyncCount = pendingCount;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  double get _totalAmount {
    return _expenses.fold(
      0.0,
      (total, expense) => total + expense.amount,
    );
  }

  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return date;

    final day = parsedDate.day.toString().padLeft(2, '0');
    final month = parsedDate.month.toString().padLeft(2, '0');
    final year = parsedDate.year;

    return '$day/$month/$year';
  }

  // ADD EXPENSE
  Future<void> _addExpense() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddExpenseScreen(),
      ),
    );

    await _refresh();
  }

  // OPEN SAVED EXPENSES
  Future<void> _openSavedExpenses() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SavedExpensesScreen(),
      ),
    );

    await _refresh();
  }

  // STAR TOGGLE
  Future<void> _toggleFavorite(ExpenseItem expense) async {
    if (expense.id == null) return;

    final expenseId = expense.id!;

    try {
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

      await _refresh();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Favorite error: $e')),
      );
    }
  }

  // EDIT EXPENSE
  Future<void> _editExpense(ExpenseItem expense) async {
    if (expense.id == null) return;

    final titleController =
        TextEditingController(text: expense.title);

    final amountController =
        TextEditingController(text: expense.amount.toString());

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Expense title',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final title = titleController.text.trim();
                final amount =
                    double.tryParse(amountController.text.trim());

                if (title.isEmpty || amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Enter valid title and amount'),
                    ),
                  );
                  return;
                }

                final updatedExpense = ExpenseItem(
                  id: expense.id,
                  title: title,
                  amount: amount,
                  category: expense.category,
                  date: expense.date,
                  synced: 0,
                  updatedAt: DateTime.now().toIso8601String(),
                );

                try {
                  await DatabaseHelper.instance
                      .updateExpense(updatedExpense);

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  await _refresh();
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Update failed: $e'),
                    ),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    titleController.dispose();
    amountController.dispose();
  }

  // DELETE + UNDO
  Future<void> _deleteExpense(ExpenseItem expense) async {
    if (expense.id == null) return;

    final wasFavorite =
        _favoriteExpenseIds.contains(expense.id);

    try {
      await DatabaseHelper.instance.removeFavorite(expense.id!);
      await DatabaseHelper.instance.deleteExpense(expense.id!);

      await _refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${expense.title} deleted'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'UNDO',
            onPressed: () async {
              try {
                final restoredExpense = ExpenseItem(
                  title: expense.title,
                  amount: expense.amount,
                  category: expense.category,
                  date: expense.date,
                  synced: 0,
                  updatedAt: DateTime.now().toIso8601String(),
                );

                final newId = await DatabaseHelper.instance
                    .addExpense(restoredExpense);

                if (wasFavorite) {
                  final restoredFavorite = FavoriteItem(
                    expenseId: newId,
                    title: expense.title,
                    amount: expense.amount,
                    category: expense.category,
                    savedOn: DateTime.now().toIso8601String(),
                  );

                  await DatabaseHelper.instance
                      .addFavorite(restoredFavorite);
                }

                await _refresh();
              } catch (e) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Undo failed: $e'),
                  ),
                );
              }
            },
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  // SIMULATE SYNC
  Future<void> _simulateSync() async {
    setState(() {
      _isSyncing = true;
    });

    try {
      final syncedRows =
          await DatabaseHelper.instance.simulateSync();

      await _refresh();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$syncedRows expenses synced successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sync failed: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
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

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 60,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Something went wrong!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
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
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Pending sync: $_pendingSyncCount',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _isSyncing
                                    ? null
                                    : _simulateSync,
                                icon: _isSyncing
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.sync),
                                label: Text(
                                  _isSyncing
                                      ? 'Syncing...'
                                      : 'Simulate sync',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: _expenses.isEmpty
                          ? EmptyState(
                              icon: Icons.receipt_long,
                              message: 'No expenses found',
                              buttonLabel: 'Add expense',
                              onButtonPressed: _addExpense,
                            )
                          : RefreshIndicator(
                              onRefresh: _refresh,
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
                                        child: Icon(Icons.receipt_long),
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
                                            tooltip: 'Edit Expense',
                                            icon: const Icon(
                                              Icons.edit,
                                              color: Colors.blue,
                                            ),
                                            onPressed: () {
                                              _editExpense(expense);
                                            },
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
                                            onPressed: () {
                                              _deleteExpense(expense);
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
