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
