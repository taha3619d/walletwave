import 'package:flutter/material.dart';

import '../models/transaction.dart';

/// The categories the form offers. New categories added here appear
/// in the dropdown automatically; give them an icon in
/// `categoryIcon()` (transaction_tile.dart) or they fall back to the
/// default icon.
const List<String> transactionCategories = [
  'Food',
  'Transport',
  'Shopping',
  'Bills',
  'Salary',
  'Freelance',
  'Health',
  'Other',
];

/// One bottom-sheet form used for both Add and Edit.
///
/// Pass [existing] to edit a transaction (the fields start filled
/// in); pass null to add a new one. On save it calls [onSave] with
/// the finished transaction — a brand-new one with a fresh id for
/// Add, or the same id with changed fields for Edit (see
/// `Transaction.copyWith`). The sheet itself never touches the list;
/// the home screen owns the list and applies the change with
/// `setState`, which is what makes the balance card, chips and list
/// all update together.
class TransactionForm extends StatefulWidget {
  final Transaction? existing;
  final ValueChanged<Transaction> onSave;
  final VoidCallback? onDelete;

  const TransactionForm({
    super.key,
    this.existing,
    required this.onSave,
    this.onDelete,
  });

  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late String _category;
  late bool _isIncome;
  late DateTime _date;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing == null ? '' : existing.amount.toStringAsFixed(2),
    );
    _category = existing?.category ?? 'Food';
    _isIncome = existing?.isIncome ?? false;
    _date = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final amount = double.parse(_amountController.text.trim());
    final transaction = widget.existing?.copyWith(
          title: _titleController.text.trim(),
          amount: amount,
          category: _category,
          date: _date,
          isIncome: _isIncome,
        ) ??
        Transaction(
          // Unique id from the current time: good enough for a local
          // list, and it can never collide with the sample ids.
          id: 't${DateTime.now().millisecondsSinceEpoch}',
          title: _titleController.text.trim(),
          amount: amount,
          category: _category,
          date: _date,
          isIncome: _isIncome,
        );
    widget.onSave(transaction);
    Navigator.of(context).pop();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Lifts the sheet above the keyboard while typing.
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Transaction' : 'Add Transaction',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Grocery Shopping',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount (\$)',
                  hintText: 'e.g. 25.50',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  final amount = double.tryParse(value?.trim() ?? '');
                  if (amount == null) {
                    return 'Please enter a valid amount';
                  }
                  if (amount <= 0) {
                    return 'Amount must be more than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: transactionCategories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 12),
              // Income / Expense toggle: two chips, exactly one selected.
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Expense'),
                    selected: !_isIncome,
                    onSelected: (_) => setState(() => _isIncome = false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Income'),
                    selected: _isIncome,
                    onSelected: (_) => setState(() => _isIncome = true),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      '${_date.day}/${_date.month}/${_date.year}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _save,
                child: Text(_isEditing ? 'Save Changes' : 'Add Transaction'),
              ),
              // Delete lives only on the edit sheet, next to Save —
              // swipe-to-delete on the list is the other way to delete.
              if (_isEditing && widget.onDelete != null) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onDelete!();
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text(
                    'Delete this transaction',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
