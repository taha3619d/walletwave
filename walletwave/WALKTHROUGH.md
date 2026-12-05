# WalletWave — Code Walkthrough

A plain-language tour of how this app is put together, so you can
understand every part and explain it in your own words.

## The big picture

WalletWave is one screen with three stacked pieces:

1. A **balance card** (how much money you have)
2. A row of **category chips** (where the money moved)
3. A **transaction list** (every individual movement)

Everything on the screen is built from one list of sample data. Change
the data and the whole screen — including the totals on the card —
updates to match.

## File by file

### `lib/models/transaction.dart` — the data shape

`Transaction` is a plain Dart class describing one money movement:

- `title` — e.g. "Grocery Shopping"
- `amount` — always a **positive** number (95.00, not -95.00)
- `category` — e.g. "Food"
- `date` — a `DateTime`
- `isIncome` — `true` if money came in, `false` if it went out

Keeping the amount positive and using `isIncome` for direction is a
deliberate choice: the UI decides the sign and colour from `isIncome`,
so the data itself never has to store "-95" or a colour.

### `lib/data/sample_transactions.dart` — the sample data

A list of 8 `Transaction` objects, newest first: a salary and a
freelance payment coming in, and groceries, bills, shopping, transport,
food and coffee going out.

The numbers are consistent on purpose:

- Income = 2200 + 600 = **$2,800.00**
- Expenses = 95 + 65 + 110 + 35 + 30 + 15 = **$350.00**
- Balance = 2800 − 350 = **$2,450.00**

### `lib/main.dart` — the screen itself

`main()` runs `WalletWaveApp`, a `MaterialApp` whose home is
`HomeScreen`.

Inside `HomeScreen.build()`:

1. **Totals are computed, not typed in.** The code filters the list
   twice — once for income, once for expenses — and adds the amounts
   with `fold`. The balance passed to the card is `income - expenses`.
   This is why the card can never disagree with the list.
2. The body is a `SingleChildScrollView` (so the whole page scrolls)
   containing a `Column`:
   - `BalanceCard`
   - `CategoryChips` (the stretch goal)
   - a "Recent Transactions" heading
   - a `ListView.builder` for the transactions
3. The inner list uses `shrinkWrap: true` and
   `NeverScrollableScrollPhysics`. That means: "take exactly as much
   height as your rows need, and let the *outer* scroll view do all
   the scrolling." Without this, two nested scrollable areas fight
   each other and Flutter throws an error.

### `lib/widgets/balance_card.dart` — the gradient card

A `Container` with a `BoxDecoration`:

- `borderRadius: BorderRadius.circular(16)` → rounded corners
- `gradient: LinearGradient(...)` → teal gradient, top-left to
  bottom-right

Inside, a `Column` shows the "Total Balance" label, the big amount,
then a `Row` with two small figures (Income with a down arrow,
Expenses with an up arrow). Each figure is its own tiny private widget
(`_SummaryFigure`) so the build method stays short and readable.

Amounts are formatted with `toStringAsFixed(2)` so 2450 always prints
as "2450.00".

### `lib/widgets/transaction_tile.dart` — one list row

Each row is a `Card` wrapping a `ListTile`:

- **leading** — a circular avatar with the category icon. The icon
  comes from `categoryIcon()`, a small function that maps a category
  name ("Food", "Bills", ...) to an `IconData`. It lives in this file
  because the chips widget reuses it too.
- **title / subtitle** — the transaction title, and below it the
  category plus a formatted date like "5 Dec 2026" (formatted by hand
  with a month-name list, so no extra package is needed).
- **trailing** — the amount. Green with a `+` for income, red with a
  `−` for expenses.

### `lib/widgets/category_chips.dart` — the stretch goal

`CategoryChips` counts the transactions per category using a
`Map<String, int>` (first loop through the list, tally each category),
then renders one `Chip` per category — icon plus "Food · 3" — in a
horizontal `ListView.separated`, so the row scrolls sideways if there
are many categories.

## Concepts worth being able to explain

- **StatelessWidget** — every widget here is stateless: the screen
  never changes after it is built, so no `setState` is needed in
  Week 1. (Weeks ahead, when transactions can be added and edited,
  this will change.)
- **const constructors** — used wherever a widget's values are known
  at compile time; Flutter can then reuse those widget instances
  instead of rebuilding them.
- **Composition** — the screen is assembled from small, single-purpose
  widgets instead of one giant build method. Each file does one job.
- **Data drives the UI** — totals, chips and rows are all derived
  from the same `sampleTransactions` list. There is exactly one
  source of truth.

## Try it yourself

1. Add a 9th transaction to `sample_transactions.dart` and re-run —
   watch the balance, the chips and the list all update together.
2. Change the gradient colours in `balance_card.dart`.
3. Add a new category (e.g. "Health") — remember to give it an icon
   in `categoryIcon()`, or it falls back to the default icon.
