# WalletWave

A personal finance app built with **Flutter**, created as the project
of the SkillMe App Developer internship (Weeks 1–2 so far).

WalletWave shows a user's money at a glance: a gradient balance card with
this month's income and expenses, a row of category summaries, and a list
of recent transactions — green for money in, red for money out. From
Week 2 the list is fully editable: add, edit and delete transactions,
and the balance updates live.

## Week 2 Features — Add / Edit / Delete (CRUD)

- **Add** — tap the **+** button to open a form: title, amount,
  category, Income/Expense toggle, and date. The form validates
  its input (a title is required, the amount must be a number above 0).
- **Edit** — tap any transaction row to reopen the same form with
  that transaction's values filled in. Saving replaces it in place
  (same id), so the balance, chips and list all update together.
- **Delete** — swipe a row left to delete it, with an **Undo** button
  in the SnackBar, or delete from the edit form. Deleted rows can be
  restored in the same place they were removed from.
- **Live totals** — the balance card is still computed from the list,
  so adding a $50 expense drops the balance by exactly $50, and
  deleting an income entry raises expenses the same way. Starting
  figures are unchanged: **$2,450.00** balance ($2,800 income −
  $350 expenses).
- **Search (stretch goal)** — a search bar above the list filters by
  title or category. Searching never changes the balance: totals and
  chips are always computed from the full list, only the displayed
  rows are filtered.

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
  main.dart                        App entry point + home screen (stateful, Week 2)
  models/
    transaction.dart               Transaction model class (+ id, copyWith)
  data/
    sample_transactions.dart       Hardcoded sample data (8 transactions)
  widgets/
    balance_card.dart              Gradient balance card
    category_chips.dart            Category count chips (stretch goal)
    transaction_tile.dart          One row of the transaction list (tap to edit)
    transaction_form.dart          Add/Edit bottom-sheet form (Week 2)
```

## Screenshots

<!-- TODO: Add 2-3 screenshots of the running app here before submitting. -->

| Home Screen |
| ----------- |
| _screenshot placeholder_ |

## Author

**Md Mehedi Hossain** — CSE undergraduate at Leading University, Sylhet.
SkillMe App Developer Internship, Weeks 1–2.
