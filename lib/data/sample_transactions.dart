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
    id: 't1',
    title: 'Coffee',
    amount: 15.00,
    category: 'Food',
    date: DateTime(2026, 12, 5),
    isIncome: false,
  ),
  Transaction(
    id: 't2',
    title: 'Grocery Shopping',
    amount: 95.00,
    category: 'Food',
    date: DateTime(2026, 12, 4),
    isIncome: false,
  ),
  Transaction(
    id: 't3',
    title: 'Dinner with Friends',
    amount: 35.00,
    category: 'Food',
    date: DateTime(2026, 12, 4),
    isIncome: false,
  ),
  Transaction(
    id: 't4',
    title: 'Freelance Project Payment',
    amount: 600.00,
    category: 'Freelance',
    date: DateTime(2026, 12, 3),
    isIncome: true,
  ),
  Transaction(
    id: 't5',
    title: 'Electricity Bill',
    amount: 65.00,
    category: 'Bills',
    date: DateTime(2026, 12, 3),
    isIncome: false,
  ),
  Transaction(
    id: 't6',
    title: 'New Shoes',
    amount: 110.00,
    category: 'Shopping',
    date: DateTime(2026, 12, 2),
    isIncome: false,
  ),
  Transaction(
    id: 't7',
    title: 'Bus & Rickshaw Fare',
    amount: 30.00,
    category: 'Transport',
    date: DateTime(2026, 12, 2),
    isIncome: false,
  ),
  Transaction(
    id: 't8',
    title: 'Monthly Salary',
    amount: 2200.00,
    category: 'Salary',
    date: DateTime(2026, 12, 1),
    isIncome: true,
  ),
];
