
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/favorite_item.dart';

class SavedExpensesScreen extends StatefulWidget {
  const SavedExpensesScreen({super.key});

  @override
  State<SavedExpensesScreen> createState() =>
      _SavedExpensesScreenState();
}

class _SavedExpensesScreenState extends State<SavedExpensesScreen> {
  List<FavoriteItem> savedExpenses = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSavedExpenses();
  }

  // Load all saved expenses from database.
  Future<void> loadSavedExpenses() async {
    final data = await DatabaseHelper.instance.getFavorites();

    if (!mounted) return;

    setState(() {
      savedExpenses = data;
      isLoading = false;
    });
  }

  // Remove favorite and refresh screen.
  Future<void> removeFavorite(int expenseId) async {
    await DatabaseHelper.instance.removeFavorite(expenseId);

    await loadSavedExpenses();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Favorite removed successfully'),
      ),
    );
  }

  // Format saved date.
  String formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) {
      return date;
    }

    final day = parsedDate.day.toString().padLeft(2, '0');
    final month = parsedDate.month.toString().padLeft(2, '0');
    final year = parsedDate.year;

    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Expenses'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadSavedExpenses,
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : savedExpenses.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_border,
                        size: 70,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'No Saved Expenses Found',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadSavedExpenses,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: savedExpenses.length,
                    itemBuilder: (context, index) {
                      final item = savedExpenses[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),

                          leading: const CircleAvatar(
                            child: Icon(
                              Icons.star,
                              color: Colors.amber,
                            ),
                          ),

                          title: Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Category: ${item.category}',
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Saved Date: ${formatDate(item.savedOn)}',
                                ),
                              ],
                            ),
                          ),

                          isThreeLine: true,

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '₹${item.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                tooltip: 'Remove Favorite',
                                onPressed: () {
                                  removeFavorite(item.expenseId);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
