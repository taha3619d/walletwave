import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/transaction_database.dart';
import '../models/transaction.dart';

/// Week 4 state management with Provider.
///
/// In Weeks 1-3 the home screen kept the transaction list in its own
/// State and called setState after every change. That works for one
/// screen, but the balance card, budget card, list and summary all
/// need the same data. Now this ChangeNotifier owns the data: any
/// widget can read it with context.watch, and every change calls
/// notifyListeners so the whole UI updates together.
class WalletProvider extends ChangeNotifier {
  WalletProvider({
    TransactionDatabase? database,
    List<Transaction>? initialTransactions,
  })  : _database = database ?? TransactionDatabase.instance,
        _initialTransactions = initialTransactions;

  // Only used by tests, so they do not need a real database.
  final List<Transaction>? _initialTransactions;

  final TransactionDatabase _database;

  static const _budgetKey = 'monthly_budget';
  static const double defaultBudget = 400;

  List<Transaction> _transactions = [];
  bool _isLoading = true;
  String? _loadError;
  double _monthlyBudget = defaultBudget;

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  double get monthlyBudget => _monthlyBudget;

  double get income => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get expenses => _transactions
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get balance => income - expenses;

  /// The month the budget is checked against: the newest month that
  /// has transactions, so the budget card is meaningful right away
  /// with the sample data instead of showing an empty month.
  DateTime get budgetMonth {
    if (_transactions.isEmpty) {
      final now = DateTime.now();
      return DateTime(now.year, now.month);
    }
    return _transactions
        .map((t) => DateTime(t.date.year, t.date.month))
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  double get budgetMonthExpenses {
    final month = budgetMonth;
    return _transactions
        .where(
          (t) =>
              !t.isIncome &&
              t.date.year == month.year &&
              t.date.month == month.month,
        )
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// 0.0 to 1.0+ : how much of the monthly budget is already spent.
  double get budgetUsedRatio =>
      _monthlyBudget <= 0 ? 0 : budgetMonthExpenses / _monthlyBudget;

  bool get isNearBudgetLimit => budgetUsedRatio > 0.8;
  bool get isOverBudget => budgetUsedRatio > 1.0;

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _monthlyBudget = prefs.getDouble(_budgetKey) ?? defaultBudget;
      _transactions =
          _initialTransactions ?? await _database.loadTransactions();
    } catch (error) {
      _loadError = 'Could not load saved transactions.';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double amount) async {
    if (amount <= 0) return;
    _monthlyBudget = amount;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_budgetKey, amount);
  }

  Future<void> addTransaction(Transaction transaction) async {
    _transactions.insert(0, transaction);
    notifyListeners();
    await _database.insertTransaction(transaction, _transactions);
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index == -1) return;
    _transactions[index] = transaction;
    notifyListeners();
    await _database.updateTransaction(transaction, _transactions);
  }

  /// Deletes and returns the removed index so Undo can restore the
  /// transaction in exactly the same place. Returns -1 if not found.
  Future<int> deleteTransaction(Transaction transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index == -1) return -1;
    _transactions.removeAt(index);
    notifyListeners();
    await _database.deleteTransaction(transaction.id, _transactions);
    return index;
  }

  Future<void> restoreTransaction(Transaction transaction, int index) async {
    final safeIndex = index.clamp(0, _transactions.length);
    _transactions.insert(safeIndex, transaction);
    notifyListeners();
    await _database.insertTransaction(transaction, _transactions);
  }
}
