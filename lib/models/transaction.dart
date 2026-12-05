/// A single money movement in WalletWave.
///
/// [amount] is always stored as a positive number; whether the money
/// came in or went out is expressed by [isIncome]. The UI uses that
/// flag to decide the sign (+ / -) and the colour (green / red).
class Transaction {
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool isIncome;

  const Transaction({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
  });
}
