import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:walletwave/data/sample_transactions.dart';
import 'package:walletwave/models/transaction.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walletwave/providers/wallet_provider.dart';
import 'package:walletwave/widgets/budget_card.dart';
import 'package:walletwave/widgets/category_pie_chart.dart';
import 'package:walletwave/widgets/monthly_summary.dart';

void main() {
  test('Transaction survives a database map round trip', () {
    final original = sampleTransactions.first;
    final restored = Transaction.fromMap(original.toMap());

    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.amount, original.amount);
    expect(restored.category, original.category);
    expect(restored.date, original.date);
    expect(restored.isIncome, original.isIncome);
  });

  testWidgets('Monthly summary shows December totals',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MonthlySummaryScreen(
          transactions: sampleTransactions,
        ),
      ),
    );

    expect(find.text('Monthly Summary'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('\$2800.00'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('\$350.00'), findsOneWidget);
    expect(find.text('Net saved'), findsOneWidget);
    expect(find.text('\$2450.00'), findsOneWidget);
    expect(find.text('Spending by category'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);
  });

  testWidgets('Category pie chart shows legend amounts',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CategoryPieChart(
            expenseByCategory: {'Food': 145, 'Shopping': 110},
          ),
        ),
      ),
    );
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('\$145.00'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
  });

  test('Budget warning triggers above 80 percent', () async {
    SharedPreferences.setMockInitialValues({});
    final wallet = WalletProvider(initialTransactions: sampleTransactions);
    await wallet.load();
    // Sample December expenses are $350. Default budget is $400,
    // so 350 / 400 = 87.5% and the warning must be on.
    expect(wallet.budgetMonthExpenses, 350);
    expect(wallet.isNearBudgetLimit, isTrue);
    expect(wallet.isOverBudget, isFalse);
    await wallet.setMonthlyBudget(300);
    expect(wallet.isOverBudget, isTrue);
  });

  testWidgets('Budget card shows the over-80-percent warning',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final wallet = WalletProvider(initialTransactions: sampleTransactions);
    await wallet.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: wallet,
        child: const MaterialApp(home: Scaffold(body: BudgetCard())),
      ),
    );
    expect(find.textContaining('over 80%'), findsOneWidget);
  });
}
