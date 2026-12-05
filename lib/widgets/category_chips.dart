import 'package:flutter/material.dart';

import '../models/transaction.dart';
import 'transaction_tile.dart';

/// STRETCH GOAL — a horizontally scrollable row of chips above the
/// transaction list, one chip per category, showing how many
/// transactions fall in that category, e.g. "Food · 3".
class CategoryChips extends StatelessWidget {
  final List<Transaction> transactions;

  const CategoryChips({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    // Count transactions per category, preserving first-seen order.
    final counts = <String, int>{};
    for (final t in transactions) {
      counts[t.category] = (counts[t.category] ?? 0) + 1;
    }

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: counts.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = counts.keys.elementAt(index);
          return Chip(
            avatar: Icon(categoryIcon(category), size: 16),
            label: Text('$category · ${counts[category]}'),
          );
        },
      ),
    );
  }
}
