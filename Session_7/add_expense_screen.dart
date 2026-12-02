
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({
    super.key,
    this.expense,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();

  // Prevent duplicate saving.
  bool _saving = false;

  bool get isEditMode => widget.expense != null;

  @override
  void initState() {
    super.initState();

    // Fill controllers when editing an existing expense.
    if (widget.expense != null) {
      titleController.text = widget.expense!.title;
      amountController.text = widget.expense!.amount.toString();
      categoryController.text = widget.expense!.category;
    }
  }

  String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter amount';
    }

    final amount = double.tryParse(value.trim());

    if (amount == null || !amount.isFinite) {
      return 'Please enter a valid number';
    }

    if (amount == 0) {
      return 'Amount cannot be zero';
    }

    if (amount < 0) {
      return 'Amount cannot be negative';
    }

    if (amount > 100000) {
      return 'Amount cannot be above ₹1,00,000';
    }

    return null;
  }

  // SAVE EXPENSE
  Future<void> saveExpense() async {
    // Stop multiple taps.
    if (_saving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _saving = true;
    });

    try {
      final oldExpense = widget.expense;

      final expense = Expense(
        id: oldExpense?.id,
        title: titleController.text.trim(),
        amount: double.parse(amountController.text.trim()),
        category: categoryController.text.trim(),
        date: oldExpense?.date ??
            DateTime.now().toIso8601String().substring(0, 10),
        note: oldExpense?.note,
      );

      // TEMPORARY DELAY FOR TESTING.
      // Remove this line after testing.
      await Future.delayed(const Duration(seconds: 2));

      if (isEditMode) {
        await DatabaseHelper.instance.updateExpense(expense);
      } else {
        await DatabaseHelper.instance.insertExpense(expense);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditMode
                ? 'Expense updated successfully'
                : 'Expense added successfully',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditMode ? 'Edit Expense' : 'Add Expense',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Expense Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_rupee),
                ),
                validator: validateAmount,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: categoryController,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  hintText: 'Food, Travel, Bills',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter category';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  // Button disabled while saving.
                  onPressed: _saving ? null : saveExpense,
                  child: _saving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          isEditMode ? 'Update Expense' : 'Save Expense',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
