import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/wallet_provider.dart';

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

/// Week 4 monthly budget card.
///
/// Shows how much of this month's budget is spent. The progress bar
/// turns orange with a warning once spending passes 80% of the
/// budget, and red once it goes over 100%. The budget amount is
/// saved with shared_preferences, so it survives an app restart.
class BudgetCard extends StatelessWidget {
  const BudgetCard({super.key});

  Future<void> _editBudget(BuildContext context) async {
    final wallet = context.read<WalletProvider>();
    final controller = TextEditingController(
      text: wallet.monthlyBudget.toStringAsFixed(0),
    );
    final saved = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Budget amount',
            prefixText: '\$',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final amount = double.tryParse(controller.text.trim());
              Navigator.pop(context, amount);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != null && saved > 0) {
      await wallet.setMonthlyBudget(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final spent = wallet.budgetMonthExpenses;
    final budget = wallet.monthlyBudget;
    final ratio = wallet.budgetUsedRatio;
    final month = wallet.budgetMonth;

    final Color barColor;
    final String? warning;
    if (wallet.isOverBudget) {
      barColor = Colors.red;
      warning = 'Over budget! You spent more than your monthly budget.';
    } else if (wallet.isNearBudgetLimit) {
      barColor = Colors.orange;
      warning = 'Warning: over 80% of your budget is already spent.';
    } else {
      barColor = Colors.teal;
      warning = null;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_monthNames[month.month - 1]} ${month.year} budget',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => _editBudget(context),
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit budget',
                ),
              ],
            ),
            Text(
              '\$${spent.toStringAsFixed(2)} of '
              '\$${budget.toStringAsFixed(2)} spent '
              '(${(ratio * 100).toStringAsFixed(0)}%)',
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 10,
              borderRadius: BorderRadius.circular(10),
              color: barColor,
              backgroundColor: barColor.withValues(alpha: 0.15),
            ),
            if (warning != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.warning_amber, color: barColor, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      warning,
                      style: TextStyle(
                        color: barColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
