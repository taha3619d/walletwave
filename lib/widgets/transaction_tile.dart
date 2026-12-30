import 'package:flutter/material.dart';

import '../models/transaction.dart';

/// Maps a category name to the icon shown for it across the app.
IconData categoryIcon(String category) {
  switch (category) {
    case 'Food':
      return Icons.restaurant;
    case 'Salary':
      return Icons.payments;
    case 'Freelance':
      return Icons.laptop_mac;
    case 'Transport':
      return Icons.directions_bus;
    case 'Shopping':
      return Icons.shopping_bag;
    case 'Bills':
      return Icons.receipt_long;
    case 'Health':
      return Icons.favorite;
    default:
      return Icons.category;
  }
}

/// One row in the transaction list: category icon, title, date, and a
/// signed amount coloured green for income and red for expenses.
class TransactionTile extends StatelessWidget {
  final Transaction transaction;

  /// Week 2: tapping a row opens the edit form for that transaction.
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = transaction.isIncome ? Colors.green : Colors.red;
    final sign = transaction.isIncome ? '+' : '-';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(categoryIcon(transaction.category), color: color),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${transaction.category} · ${_formatDate(transaction.date)}',
        ),
        trailing: Text(
          '$sign\$${transaction.amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// Formats a date like "5 Dec 2026" without needing the intl package.
  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
