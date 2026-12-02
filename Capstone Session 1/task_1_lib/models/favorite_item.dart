class FavoriteItem {
  final int? id;
  final int expenseId;
  final String title;
  final double amount;
  final String category;
  final String savedOn;

  FavoriteItem({
    this.id,
    required this.expenseId,
    required this.title,
    required this.amount,
    required this.category,
    required this.savedOn,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'expense_id': expenseId,
      'title': title,
      'amount': amount,
      'category': category,
      'saved_on': savedOn,
    };
  }

  factory FavoriteItem.fromMap(Map<String, dynamic> map) {
    return FavoriteItem(
      id: map['id'],
      expenseId: map['expense_id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      category: map['category'],
      savedOn: map['saved_on'],
    );
  }
}