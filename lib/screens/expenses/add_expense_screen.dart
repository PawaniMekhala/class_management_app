import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/expense_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/expense_category_provider.dart';

class AddExpenseScreen extends StatefulWidget {
  final Map<String, dynamic>? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _referenceController = TextEditingController();
  final _otherReasonController = TextEditingController();

  String? _selectedCategory;
  String _selectedPaymentMethod = 'Cash';
  DateTime _selectedDate = DateTime.now();

  final List<String> _paymentMethods = [
    'Cash',
    'Bank Transfer',
    'Card',
    'Cheque',
  ];

  @override
  void initState() {
    super.initState();

    final expense = widget.expense;

    if (expense != null) {
      _amountController.text = expense['amount']?.toString() ?? '';
      _descriptionController.text = expense['description']?.toString() ?? '';
      _referenceController.text = expense['reference']?.toString() ?? '';
      _otherReasonController.text = expense['reason']?.toString() ?? '';

      _selectedCategory = expense['category']?.toString();

      final paymentMethod = expense['paymentMethod']?.toString() ?? 'Cash';

      _selectedPaymentMethod = paymentMethod == 'BankTransfer'
          ? 'Bank Transfer'
          : paymentMethod;

      final expenseDate = expense['date']?.toString();

      if (expenseDate != null) {
        try {
          final parts = expenseDate.split(' ');

          if (parts.length == 3) {
            const months = [
              'Jan',
              'Feb',
              'Mar',
              'Apr',
              'May',
              'Jun',
              'Jul',
              'Aug',
              'Sep',
              'Oct',
              'Nov',
              'Dec',
            ];

            final monthIndex = months.indexOf(parts[1]);

            if (monthIndex != -1) {
              _selectedDate = DateTime(
                int.parse(parts[2]),
                monthIndex + 1,
                int.parse(parts[0]),
              );
            }
          }
        } catch (_) {
          // Keep today's date if the existing date is invalid.
        }
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _referenceController.dispose();
    _otherReasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.trim());

    final categoryProvider = context.read<ExpenseCategoryProvider>();

    final matchingCategories = categoryProvider.apiCategories
        .where((category) => category.name == _selectedCategory)
        .toList();

    if (matchingCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a valid expense category')),
      );
      return;
    }

    final categoryId = matchingCategories.first.id;

    final expenseDate =
        '${_selectedDate.year}-'
        '${_selectedDate.month.toString().padLeft(2, '0')}-'
        '${_selectedDate.day.toString().padLeft(2, '0')}';

    final description = _descriptionController.text.trim().isNotEmpty
        ? _descriptionController.text.trim()
        : _selectedCategory == 'Other'
        ? _otherReasonController.text.trim()
        : _selectedCategory!;

    final method = _selectedPaymentMethod == 'Bank Transfer'
        ? 'BankTransfer'
        : _selectedPaymentMethod;

    final reference = _referenceController.text.trim().isEmpty
        ? null
        : _referenceController.text.trim();

    try {
      final Map<String, dynamic> result;

      if (widget.expense != null) {
        final expenseId = widget.expense!['id']?.toString();

        if (expenseId == null || expenseId.isEmpty) {
          throw Exception('Expense ID not found. Cannot update expense.');
        }

        result = await ExpenseService().updateExpense(
          id: expenseId,
          expenseCategoryId: categoryId,
          amount: amount,
          description: description,
          expenseDate: expenseDate,
          method: method,
          reference: reference,
        );
      } else {
        result = await ExpenseService().createExpense(
          expenseCategoryId: categoryId,
          amount: amount,
          description: description,
          expenseDate: expenseDate,
          method: method,
          reference: reference,
        );
      }

      final updatedExpense = {
        ...result,
        if (widget.expense != null) ...widget.expense!,
        'id': widget.expense?['id'] ?? result['id'],
        'name': description,
        'category': _selectedCategory!,
        'amount': amount,
        'date':
            '${_selectedDate.day.toString().padLeft(2, '0')} '
            '${_selectedDate.month.toString().padLeft(2, '0')} '
            '${_selectedDate.year}',
        'description': _descriptionController.text.trim(),
        'reason': _selectedCategory == 'Other'
            ? _otherReasonController.text.trim()
            : '',
        'paymentMethod': _selectedPaymentMethod,
        'reference': _referenceController.text.trim(),
        'expenseCategoryId': categoryId,
      };

      if (!mounted) return;

      Navigator.pop(context, updatedExpense);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.expense == null
                ? 'Failed to save expense: $e'
                : 'Failed to update expense: $e',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = context.watch<ExpenseCategoryProvider>();
    final categories = categoryProvider.categories;
    final apiCategories = categoryProvider.apiCategories;

    final isOther = _selectedCategory == 'Other';

    // Ensure the selected value still exists in the category list.
    final selectedCategory = categories.contains(_selectedCategory)
        ? _selectedCategory
        : null;

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: Text(
          widget.expense == null ? 'Add Expense' : 'Edit Expense',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // _sectionTitle('Expense details'),
            // const SizedBox(height: 14),

            _fieldLabel('Expense category'),
            DropdownButtonFormField<String>(
              initialValue: selectedCategory,
              decoration: _inputDecoration('Select category'),
              items: apiCategories.isNotEmpty
                  ? apiCategories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category.name,
                        child: Text(category.name),
                      );
                    }).toList()
                  : categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value;

                  if (value != 'Other') {
                    _otherReasonController.clear();
                  }
                });
              },
              validator: (value) =>
                  value == null ? 'Please select a category' : null,
            ),

            if (isOther) ...[
              const SizedBox(height: 7),
              _fieldLabel('Reason for other expense'),
              TextFormField(
                controller: _otherReasonController,
                decoration: _inputDecoration('Enter the reason'),
                maxLines: 2,
                validator: (value) {
                  if (isOther && (value == null || value.trim().isEmpty)) {
                    return 'Please enter a reason';
                  }
                  return null;
                },
              ),
            ],

            const SizedBox(height: 7),
            _fieldLabel('Amount'),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _inputDecoration('Enter amount'),
              validator: (value) {
                final amount = double.tryParse(value ?? '');
                if (amount == null || amount <= 0) {
                  return 'Enter a valid amount';
                }
                return null;
              },
            ),

            const SizedBox(height: 7),
            _fieldLabel('Expense date'),
            InkWell(
              onTap: _selectDate,
              child: InputDecorator(
                decoration: _inputDecoration('Select date'),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${_selectedDate.day.toString().padLeft(2, '0')}/'
                        '${_selectedDate.month.toString().padLeft(2, '0')}/'
                        '${_selectedDate.year}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.authHeading,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.calendar_month_outlined,
                      color: AppColors.authIcon,
                      size: 19,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 7),
            _fieldLabel('Description'),
            TextFormField(
              controller: _descriptionController,
              decoration: _inputDecoration('Enter expense description'),
              maxLines: 3,
            ),

            const SizedBox(height: 7),
            _fieldLabel('Payment method'),
            DropdownButtonFormField<String>(
              initialValue: _selectedPaymentMethod,
              decoration: _inputDecoration('Select payment method'),
              items: _paymentMethods.map((method) {
                return DropdownMenuItem(value: method, child: Text(method));
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedPaymentMethod = value;
                  });
                }
              },
            ),

            const SizedBox(height: 7),
            _fieldLabel('Reference number (optional)'),
            TextFormField(
              controller: _referenceController,
              decoration: _inputDecoration('Enter reference number'),
            ),

            const SizedBox(height: 20),

            PrimaryButton(
              text: widget.expense == null ? 'Save Expense' : 'Update Expense',
              onPressed: _saveExpense,
              icon: Icons.save_outlined,
            ),
          ],
        ),
      ),
    );
  }

  // Widget _sectionTitle(String title) {
  //   return Text(
  //     title,
  //     style: const TextStyle(
  //       fontSize: 15,
  //       fontWeight: FontWeight.w600,
  //       color: AppColors.authHeading,
  //     ),
  //   );
  // }

  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.authHeading,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: AppColors.authIcon),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.profileDivider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.profileDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }
}
