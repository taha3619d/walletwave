import 'package:flutter/material.dart';

import 'data/transaction_database.dart';
import 'models/transaction.dart';
import 'widgets/balance_card.dart';
import 'widgets/category_chips.dart';
import 'widgets/monthly_summary.dart';
import 'widgets/transaction_form.dart';
import 'widgets/transaction_tile.dart';

void main() {
  runApp(const WalletWaveApp());
}

class WalletWaveApp extends StatelessWidget {
  const WalletWaveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WalletWave',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

/// Week 3: transactions are loaded from local storage.
///
/// Week 2 kept the list only in memory, so restarting the app lost
/// every change. Now the home screen loads from
/// [TransactionDatabase] (sqflite on mobile/desktop, browser local
/// storage on web) and writes every add, edit, delete and undo back
/// to storage. The balance card, chips, list and monthly summary
/// are still computed from the same in-memory list, so they can
/// never disagree with each other.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TransactionDatabase _database = TransactionDatabase.instance;

  List<Transaction> _transactions = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final transactions = await _database.loadTransactions();
      if (!mounted) return;
      setState(() {
        _transactions = transactions;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load saved transactions.';
        _isLoading = false;
      });
    }
  }

  // Stretch goal: search filters only the displayed list. Totals and
  // chips are always computed from the full list, so searching never
  // changes the balance.
  String _searchQuery = '';

  List<Transaction> get _visibleTransactions {
    if (_searchQuery.trim().isEmpty) return _transactions;
    final query = _searchQuery.toLowerCase();
    return _transactions
        .where(
          (t) =>
              t.title.toLowerCase().contains(query) ||
              t.category.toLowerCase().contains(query),
        )
        .toList();
  }

  void _openForm({Transaction? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TransactionForm(
        existing: existing,
        onSave: (transaction) async {
          setState(() {
            if (existing == null) {
              // Newest first, matching the sample data order.
              _transactions.insert(0, transaction);
            } else {
              final index = _transactions.indexWhere(
                (t) => t.id == transaction.id,
              );
              if (index != -1) _transactions[index] = transaction;
            }
          });
          if (existing == null) {
            await _database.insertTransaction(
              transaction,
              _transactions,
            );
          } else {
            await _database.updateTransaction(
              transaction,
              _transactions,
            );
          }
        },
        onDelete: existing == null
            ? null
            : () => _deleteTransaction(existing),
      ),
    );
  }

  Future<void> _deleteTransaction(Transaction transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index == -1) return;
    setState(() => _transactions.removeAt(index));
    await _database.deleteTransaction(transaction.id, _transactions);
    if (!mounted) return;
    // Undo: the deleted row comes back in exactly the same place,
    // and is written back to storage as well.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${transaction.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            setState(() => _transactions.insert(index, transaction));
            await _database.insertTransaction(
              transaction,
              _transactions,
            );
          },
        ),
      ),
    );
  }

  void _openMonthlySummary() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MonthlySummaryScreen(
          transactions: List.of(_transactions),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Totals are computed from the full list, so the balance card
    // always agrees with the data: balance = income - expenses.
    final income = _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expenses = _transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    final visible = _visibleTransactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WalletWave'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _openMonthlySummary,
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Monthly summary',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Add transaction',
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_loadError!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loadTransactions,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BalanceCard(
              balance: income - expenses,
              income: income,
              expenses: expenses,
            ),
            const SizedBox(height: 20),
            // Stretch goal: category chips with per-category counts.
            CategoryChips(transactions: _transactions),
            const SizedBox(height: 16),
            // Stretch goal: search by title or category.
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search transactions…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 20),
            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (visible.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No transactions found.\nTap + to add one.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              // shrinkWrap + NeverScrollableScrollPhysics lets this
              // list live inside the outer SingleChildScrollView
              // without two scroll areas fighting each other.
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final transaction = visible[index];
                  // Dismissible = swipe-to-delete. The key must be
                  // the transaction id, not the list index, or
                  // Flutter can delete the wrong row after a search
                  // or an edit reorders the list.
                  return Dismissible(
                    key: ValueKey(transaction.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (_) =>
                        _deleteTransaction(transaction),
                    child: TransactionTile(
                      transaction: transaction,
                      // Tap a row to edit it.
                      onTap: () => _openForm(existing: transaction),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
