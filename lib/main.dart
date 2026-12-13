import 'package:flutter/material.dart';

import 'data/sample_transactions.dart';
import 'models/transaction.dart';
import 'widgets/balance_card.dart';
import 'widgets/category_chips.dart';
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

/// Week 2: the home screen is now stateful.
///
/// Week 1 could be a `StatelessWidget` because the list never
/// changed. Now the user can add, edit and delete transactions, so
/// the screen owns a mutable copy of the sample list
/// (`_transactions`) and every change goes through `setState` —
/// which rebuilds the balance card, the category chips and the list
/// from the same list, so they can never disagree.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // A copy, not the sample list itself, so edits never mutate the
  // shared sample data.
  final List<Transaction> _transactions = List.of(sampleTransactions);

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
        onSave: (transaction) {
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
        },
        onDelete: existing == null
            ? null
            : () => _deleteTransaction(existing),
      ),
    );
  }

  void _deleteTransaction(Transaction transaction) {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index == -1) return;
    setState(() => _transactions.removeAt(index));
    // Undo: the deleted row comes back in exactly the same place.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${transaction.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _transactions.insert(index, transaction));
          },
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: 'Add transaction',
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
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
