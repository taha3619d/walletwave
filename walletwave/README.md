# WalletWave

A personal finance app home screen built with **Flutter**, created as the
**Week 1 project** of the SkillMe App Developer internship.

WalletWave shows a user's money at a glance: a gradient balance card with
this month's income and expenses, a row of category summaries, and a list
of recent transactions — green for money in, red for money out.

## Week 1 Features

- **Balance card** — gradient container with rounded corners showing
  Total Balance (**$2,450.00**), plus Income ($2,800.00) and Expenses
  ($350.00) for the month. The figures are *computed* from the
  transaction data, so they always add up.
- **Transaction list** — 8 sample transactions rendered with
  `ListView.builder`; each row shows a category icon, title, category,
  date, and a signed amount (+ green / − red).
- **Category chips (stretch goal)** — a horizontally scrollable row of
  chips above the list showing the transaction count per category,
  e.g. `Food · 3`.
- **Clean structure** — the transaction data lives in a `Transaction`
  model class, sample data is separate from the UI, and the screen is
  built from small reusable widgets (`BalanceCard`, `CategoryChips`,
  `TransactionTile`).

## How to Run

You need the [Flutter SDK](https://flutter.dev/docs/get-started/install)
installed, then:

```bash
flutter pub get
flutter run
```

Run `flutter doctor` first if you want to verify your setup.

## Tech Used

- Flutter & Dart
- Material 3 (`ColorScheme.fromSeed`)
- No external packages — layout and styling use only the Flutter SDK
  (`Column`, `Row`, `ListView.builder`, `Container` with `BoxDecoration`
  gradients)

## Project Structure

```
lib/
  main.dart                        App entry point + home screen
  models/
    transaction.dart               Transaction model class
  data/
    sample_transactions.dart       Hardcoded sample data (8 transactions)
  widgets/
    balance_card.dart              Gradient balance card
    category_chips.dart            Category count chips (stretch goal)
    transaction_tile.dart          One row of the transaction list
```

## Screenshots

<!-- TODO: Add 2-3 screenshots of the running app here before submitting. -->

| Home Screen |
| ----------- |
| _screenshot placeholder_ |

## Author

**Md Mehedi Hossain** — CSE undergraduate at Leading University, Sylhet.
SkillMe App Developer Internship, Week 1.
