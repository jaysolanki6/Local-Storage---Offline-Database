Future<int> addFavorite(FavoriteItem favorite) async {
  final db = await database;

  return await db.insert(
    'favorites',
    favorite.toMap(),
    conflictAlgorithm: ConflictAlgorithm.ignore,
  );
}

Future<int> removeFavorite(int expenseId) async {
  final db = await database;

  return await db.delete(
    'favorites',
    where: 'expense_id = ?',
    whereArgs: [expenseId],
  );
}

Future<List<FavoriteItem>> getFavorites() async {
  final db = await database;

  final result = await db.query(
    'favorites',
    orderBy: 'id DESC',
  );

  return result.map((map) => FavoriteItem.fromMap(map)).toList();
}