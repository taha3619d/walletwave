import 'package:flutter_test/flutter_test.dart';

import 'package:walletwave/main.dart';

void main() {
  testWidgets('Home screen shows balance card and transactions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WalletWaveApp());

    // AppBar title and the balance card figures.
    expect(find.text('WalletWave'), findsOneWidget);
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.text('\$2450.00'), findsOneWidget);

    // Section heading and at least one sample transaction.
    expect(find.text('Recent Transactions'), findsOneWidget);
    expect(find.text('Monthly Salary'), findsOneWidget);
  });

  testWidgets('Add button opens the transaction form',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WalletWaveApp());

    // The + button is present, and tapping it opens the Add form.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Add Transaction'), findsWidgets);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Amount (\$)'), findsOneWidget);
  });
}
