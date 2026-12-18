import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ExpenseCategoryDialog extends StatefulWidget {
  final String title;
  final String initialName;
  final List<String> existingCategories;
  final int? editingIndex;

  const ExpenseCategoryDialog({
    super.key,
    required this.title,
    required this.initialName,
    required this.existingCategories,
    this.editingIndex,
  });

  @override
  State<ExpenseCategoryDialog> createState() => _ExpenseCategoryDialogState();
}

class _ExpenseCategoryDialogState extends State<ExpenseCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.authHeading,
        ),
      ),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
          decoration: InputDecoration(
            labelText: 'Category name',
            hintText: 'Enter category name',
            labelStyle: const TextStyle(
              fontSize: 12,
              color: AppColors.authIcon,
            ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
          validator: (value) {
            final name = value?.trim() ?? '';

            if (name.isEmpty) {
              return 'Please enter a category name.';
            }

            final duplicate = widget.existingCategories.asMap().entries.any((
              entry,
            ) {
              if (entry.key == widget.editingIndex) return false;

              return entry.value.toLowerCase() == name.toLowerCase();
            });

            if (duplicate) {
              return 'This category already exists.';
            }

            return null;
          },
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.authIcon),
          ),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: Text(widget.editingIndex == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
