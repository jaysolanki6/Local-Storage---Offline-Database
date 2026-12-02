
class ExpenseItem {
  final int? id;
  final String title;
  final double amount;
  final String category;
  final String date;
  final int synced;
  final String? updatedAt;

  ExpenseItem({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.synced = 0,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date,
      'synced': synced,
      'updated_at': updatedAt,
    };
  }

  factory ExpenseItem.fromMap(Map<String, dynamic> map) {
    return ExpenseItem(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      date: map['date'] as String,
      synced: (map['synced'] as int?) ?? 0,
      updatedAt: map['updated_at'] as String?,
    );
  }
}
