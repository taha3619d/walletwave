import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:walletwave/data/sample_transactions.dart';
import 'package:walletwave/models/transaction.dart';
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
    expect(find.text('Food'), findsOneWidget);
  });
}
