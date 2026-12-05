import '../models/transaction.dart';

/// Hardcoded sample data for Week 1.
///
/// The numbers are deliberately consistent:
///   Income   = 2200.00 + 600.00                          = $2,800.00
///   Expenses = 95 + 65 + 110 + 35 + 30 + 15              =   $350.00
///   Balance  = Income - Expenses                         = $2,450.00
///
/// In main.dart the totals are *computed* from this list, so the
/// balance card can never disagree with the transactions below it.
final List<Transaction> sampleTransactions = [
  Transaction(
    title: 'Coffee',
    amount: 15.00,
    category: 'Food',
    date: DateTime(2026, 12, 5),
    isIncome: false,
  ),
  Transaction(
    title: 'Grocery Shopping',
    amount: 95.00,
    category: 'Food',
    date: DateTime(2026, 12, 4),
    isIncome: false,
  ),
  Transaction(
    title: 'Dinner with Friends',
    amount: 35.00,
    category: 'Food',
    date: DateTime(2026, 12, 4),
    isIncome: false,
  ),
  Transaction(
    title: 'Freelance Project Payment',
    amount: 600.00,
    category: 'Freelance',
    date: DateTime(2026, 12, 3),
    isIncome: true,
  ),
  Transaction(
    title: 'Electricity Bill',
    amount: 65.00,
    category: 'Bills',
    date: DateTime(2026, 12, 3),
    isIncome: false,
  ),
  Transaction(
    title: 'New Shoes',
    amount: 110.00,
    category: 'Shopping',
    date: DateTime(2026, 12, 2),
    isIncome: false,
  ),
  Transaction(
    title: 'Bus & Rickshaw Fare',
    amount: 30.00,
    category: 'Transport',
    date: DateTime(2026, 12, 2),
    isIncome: false,
  ),
  Transaction(
    title: 'Monthly Salary',
    amount: 2200.00,
    category: 'Salary',
    date: DateTime(2026, 12, 1),
    isIncome: true,
  ),
];
