/// A single money movement in WalletWave.
///
/// [amount] is always stored as a positive number; whether the money
/// came in or went out is expressed by [isIncome]. The UI uses that
/// flag to decide the sign (+ / -) and the colour (green / red).
///
/// [id] is a stable identifier for the transaction. Week 1 did not
/// need one because the list never changed; Week 2 does, because
/// adding, editing and swipe-to-delete all need to find the exact
/// transaction to change, even after the list is reordered or
/// filtered by search.
class Transaction {
  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;

  const Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });

  /// Converts the transaction to a database row.
  ///
  /// SQLite has no boolean or date type, so [isIncome] is stored as
  /// 1/0 and [date] as an ISO-8601 string. The same map is used for
  /// JSON storage on web, where sqflite is not available.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'is_income': isIncome ? 1 : 0,
    };
  }

  factory Transaction.fromMap(Map<String, Object?> map) {
    return Transaction(
      id: map['id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      isIncome: map['is_income'] == 1 || map['is_income'] == true,
    );
  }

  /// Returns a copy with only the given fields changed.
  /// Used by the edit form: the edited transaction keeps its [id],
  /// so the list can replace the old version in place.
  Transaction copyWith({
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    bool? isIncome,
  }) {
    return Transaction(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      isIncome: isIncome ?? this.isIncome,
    );
  }
}
