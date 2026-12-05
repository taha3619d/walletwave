import 'package:flutter/material.dart';

import 'data/sample_transactions.dart';
import 'widgets/balance_card.dart';
import 'widgets/category_chips.dart';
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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Totals are computed from the sample data, so the balance card
    // always agrees with the list: balance = income - expenses.
    final income = sampleTransactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expenses = sampleTransactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('WalletWave'),
        centerTitle: true,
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
            CategoryChips(transactions: sampleTransactions),
            const SizedBox(height: 20),
            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // shrinkWrap + NeverScrollableScrollPhysics lets this list
            // live inside the outer SingleChildScrollView without two
            // scroll areas fighting each other.
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sampleTransactions.length,
              itemBuilder: (context, index) {
                return TransactionTile(
                  transaction: sampleTransactions[index],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
