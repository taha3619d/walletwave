import 'package:flutter/material.dart';

import '../models/transaction.dart';
import 'category_pie_chart.dart';

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Week 3 monthly summary.
///
/// The screen receives the full transaction list and filters it to
/// one selected month. Income, expenses, net savings and the
/// category breakdown are all computed from that filtered list, so
/// the summary always agrees with the home screen totals.
class MonthlySummaryScreen extends StatefulWidget {
  final List<Transaction> transactions;

  const MonthlySummaryScreen({super.key, required this.transactions});

  @override
  State<MonthlySummaryScreen> createState() => _MonthlySummaryScreenState();
}

class _MonthlySummaryScreenState extends State<MonthlySummaryScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    // Start on the newest month that actually has data, so the
    // summary is useful immediately with the sample transactions.
    if (widget.transactions.isNotEmpty) {
      _selectedMonth = widget.transactions
          .map((t) => DateTime(t.date.year, t.date.month))
          .reduce((a, b) => a.isAfter(b) ? a : b);
    }
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final monthly = widget.transactions
        .where(
          (t) =>
              t.date.year == _selectedMonth.year &&
              t.date.month == _selectedMonth.month,
        )
        .toList();

    final income =
        monthly.where((t) => t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
    final expenses =
        monthly.where((t) => !t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
    final net = income - expenses;

    final expenseByCategory = <String, double>{};
    for (final transaction in monthly.where((t) => !t.isIncome)) {
      expenseByCategory.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    final categories = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Summary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Previous month',
              ),
              Text(
                '${_monthNames[_selectedMonth.month - 1]} '
                '${_selectedMonth.year}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Next month',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SummaryCard(
            title: 'Income',
            amount: income,
            icon: Icons.arrow_downward,
            color: Colors.green,
          ),
          _SummaryCard(
            title: 'Expenses',
            amount: expenses,
            icon: Icons.arrow_upward,
            color: Colors.red,
          ),
          _SummaryCard(
            title: net >= 0 ? 'Net saved' : 'Net overspent',
            amount: net.abs(),
            icon: Icons.savings_outlined,
            color: Colors.teal,
          ),
          const SizedBox(height: 12),
          Text(
            '${monthly.length} transactions this month',
            style: TextStyle(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 24),
          const Text(
            'Spending by category',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          CategoryPieChart(expenseByCategory: expenseByCategory),
          const SizedBox(height: 20),
          if (categories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text('No expenses recorded for this month.'),
              ),
            )
          else
            for (final entry in categories)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key),
                        Text(
                          '\$${entry.value.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: expenses == 0 ? 0 : entry.value / expenses,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        trailing: Text(
          '\$${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
