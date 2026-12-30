# WalletWave

A personal finance app built with **Flutter**, created as the project
of the SkillMe App Developer internship (Weeks 1–4).

WalletWave shows a user's money at a glance: a gradient balance card with
this month's income and expenses, a row of category summaries, and a list
of recent transactions — green for money in, red for money out. From
Week 2 the list is fully editable: add, edit and delete transactions,
and the balance updates live. From Week 3 those changes are saved in a
local database, so they are still there after restarting the app.

## Week 4 Features — Provider, Pie Chart & Budget

- **Provider state management** — all app data now lives in a
  `WalletProvider` (`ChangeNotifier`) instead of the home screen's
  own State. The balance card, budget card, chips, list and summary
  all read from the same provider, and `notifyListeners()` rebuilds
  them together after every add, edit, delete or undo.
- **Category pie chart** — the monthly summary now draws an
  `fl_chart` pie chart of spending by category, with percentage
  labels on the slices and a colour legend with amounts.
- **Monthly budget with warning** — set a monthly budget (default
  $400) from the budget card on the home screen. The progress bar
  turns orange with a warning once spending passes **80%** of the
  budget and red once it goes **over 100%**. The budget is saved
  with `shared_preferences`, so it survives an app restart.
- **Material 3 polish** — seed-colour Material 3 theme throughout,
  cards, filled buttons and a custom WalletWave app icon
  (`assets/app_icon.png`, also used for the web icons).
- **Release build** — version bumped to `2.0.0+4`. Build the
  release APK with `flutter build apk --release` (see below).

## Week 3 Features — Local Database & Monthly Summary

- **sqflite database** — transactions are stored in a local SQLite
  database (`walletwave.db`) through the `sqflite` package. The
  `transactions` table stores id, title, amount, category, date and
  income/expense flag.
- **Persistent CRUD** — adding, editing, deleting and undoing a
  delete all write through to storage immediately. Restarting the
  app reloads the saved transactions instead of resetting to the
  sample data.
- **First-launch seed data** — when the database is empty, the 8
  sample transactions are inserted once as starter data.
- **Monthly summary** — tap the chart icon in the app bar to see a
  month-by-month summary: income, expenses, net saved/overspent,
  transaction count, and spending by category with progress bars.
  Previous/next month buttons move between months.
- **Web fallback** — sqflite does not run on Flutter web, so the web
  build stores the same transaction data as JSON in browser local
  storage through `shared_preferences`. The UI code is identical;
  only the storage backend changes.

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

To build a release APK (Android):

```bash
flutter build apk --release
```

The APK is created at
`build/app/outputs/flutter-apk/app-release.apk`. If the `android/`
folder is missing in your copy, run `flutter create .` once first to
regenerate the platform folders, then build again.

Run `flutter doctor` first if you want to verify your setup.

## Tech Used

- Flutter & Dart
- Material 3 (`ColorScheme.fromSeed`)
- `sqflite` + `path` for the local SQLite database (Week 3)
- `shared_preferences` for browser local storage on web (Week 3) and the saved monthly budget (Week 4)
- `provider` for state management (Week 4)
- `fl_chart` for the category pie chart (Week 4)

## Project Structure

```
lib/
  main.dart                        App entry point + home screen
  providers/
    wallet_provider.dart           Provider state: data, totals, budget (Week 4)
  models/
    transaction.dart               Transaction model (+ id, copyWith, toMap/fromMap)
  data/
    sample_transactions.dart       Starter data seeded on first launch
    transaction_database.dart      sqflite database + web local-storage fallback
  widgets/
    balance_card.dart              Gradient balance card
    category_chips.dart            Category count chips (stretch goal)
    transaction_tile.dart          One row of the transaction list (tap to edit)
    transaction_form.dart          Add/Edit bottom-sheet form (Week 2)
    monthly_summary.dart           Monthly summary screen (Week 3)
    budget_card.dart               Monthly budget + 80% warning (Week 4)
    category_pie_chart.dart        fl_chart pie chart (Week 4)
```

## Screenshots

<!-- TODO: Add 2-3 screenshots of the running app here before submitting. -->

| Home Screen |
| ----------- |
| _screenshot placeholder_ |

## Author

**Md Mehedi Hossain** — CSE undergraduate at Leading University, Sylhet.
SkillMe App Developer Internship, Weeks 1–4.
