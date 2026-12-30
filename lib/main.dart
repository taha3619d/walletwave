import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/transaction.dart';
import 'providers/wallet_provider.dart';
import 'widgets/balance_card.dart';
import 'widgets/budget_card.dart';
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
    // Week 4: Provider holds the app state. ChangeNotifierProvider
    // creates one WalletProvider for the whole app and rebuilds any
    // widget that watches it whenever the data changes.
    return ChangeNotifierProvider(
      create: (_) => WalletProvider()..load(),
      child: MaterialApp(
        title: 'WalletWave',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}

/// Home screen. All transaction data now lives in [WalletProvider];
/// this screen only keeps the search text, which is local UI state.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  void _openForm({Transaction? existing}) {
    final wallet = context.read<WalletProvider>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TransactionForm(
        existing: existing,
        onSave: (transaction) async {
          if (existing == null) {
            await wallet.addTransaction(transaction);
          } else {
            await wallet.updateTransaction(transaction);
          }
        },
        onDelete: existing == null ? null : () => _deleteTransaction(existing),
      ),
    );
  }

  Future<void> _deleteTransaction(Transaction transaction) async {
    final wallet = context.read<WalletProvider>();
    final index = await wallet.deleteTransaction(transaction);
    if (index == -1 || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${transaction.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => wallet.restoreTransaction(transaction, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wallet = context.watch<WalletProvider>();
    final transactions = wallet.transactions;

    // Search filters only the displayed list. Totals, chips and the
    // budget always use the full list, so searching never changes
    // the balance.
    final query = _searchQuery.trim().toLowerCase();
    final visible = query.isEmpty
        ? transactions
        : transactions
            .where(
              (t) =>
                  t.title.toLowerCase().contains(query) ||
                  t.category.toLowerCase().contains(query),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('WalletWave'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: wallet.isLoading
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => MonthlySummaryScreen(
                          transactions: List.of(transactions),
                        ),
                      ),
                    ),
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
      body: wallet.isLoading
          ? const Center(child: CircularProgressIndicator())
          : wallet.loadError != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(wallet.loadError!),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: wallet.load,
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
                        balance: wallet.balance,
                        income: wallet.income,
                        expenses: wallet.expenses,
                      ),
                      const SizedBox(height: 16),
                      const BudgetCard(),
                      const SizedBox(height: 20),
                      CategoryChips(transactions: transactions),
                      const SizedBox(height: 16),
                      TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search transactions…',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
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
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final transaction = visible[index];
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
