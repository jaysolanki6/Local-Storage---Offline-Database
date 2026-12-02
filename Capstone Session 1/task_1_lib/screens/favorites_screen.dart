import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/favorite_item.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() =>
      _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<FavoriteItem> favorites = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final result =
        await DatabaseHelper.instance.getFavorites();

    if (!mounted) return;

    setState(() {
      favorites = result;
      loading = false;
    });
  }

  Future<void> removeFavorite(int expenseId) async {
    await DatabaseHelper.instance.removeFavorite(expenseId);
    await loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
              ? const Center(
                  child: Text('No favorite expenses found'),
                )
              : ListView.builder(
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final item = favorites[index];

                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: const Icon(
                          Icons.favorite,
                          color: Colors.red,
                        ),
                        title: Text(item.title),
                        subtitle: Text(
                          '${item.category} • ₹${item.amount}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            removeFavorite(item.expenseId);
                          },
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}