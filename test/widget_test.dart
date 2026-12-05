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
}
