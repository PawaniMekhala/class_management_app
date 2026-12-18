import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/selected_institute_provider.dart';
import '../../providers/expense_category_provider.dart';
import '../../widgets/buttons/register_fab.dart';
import 'widgets/expense_category_dialog.dart';

class ExpenseCategoriesScreen extends StatelessWidget {
  const ExpenseCategoriesScreen({super.key});

  Future<void> _addCategory(BuildContext context) async {
    final provider = context.read<ExpenseCategoryProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await showDialog<String>(
      context: context,
      builder: (_) => ExpenseCategoryDialog(
        title: 'New category',
        initialName: '',
        existingCategories: provider.categories,
      ),
    );

    if (!context.mounted || result == null) return;

    final added = provider.addCategory(result);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          added
              ? 'Category added successfully.'
              : 'This category already exists.',
        ),
      ),
    );
  }

  Future<void> _editCategory(BuildContext context, int index) async {
    final provider = context.read<ExpenseCategoryProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await showDialog<String>(
      context: context,
      builder: (_) => ExpenseCategoryDialog(
        title: 'Edit category',
        initialName: provider.categories[index],
        existingCategories: provider.categories,
        editingIndex: index,
      ),
    );

    if (!context.mounted || result == null) return;

    final updated = provider.updateCategory(index, result);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'Category updated successfully.'
              : 'Unable to update category.',
        ),
      ),
    );
  }

  Future<void> _deleteCategory(BuildContext context, int index) async {
    final provider = context.read<ExpenseCategoryProvider>();
    final category = provider.categories[index];

    if (category == 'Other') return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete category?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "$category"?',
          style: const TextStyle(fontSize: 13, color: AppColors.authIcon),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.authIcon),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!context.mounted || confirmed != true) return;

    final deleted = provider.deleteCategory(index);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Category deleted successfully.'
              : 'Unable to delete category.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();
    final categoryProvider = context.watch<ExpenseCategoryProvider>();

    final canView = permissions.canViewModule('Expense Categories');
    final canCreate = permissions.canCreateModule('Expense Categories');
    final canEdit = permissions.canEditModule('Expense Categories');
    final canDelete = permissions.canDeleteModule('Expense Categories');

    if (!canView) {
      return const Center(
        child: Text('You do not have permission to view expense categories.'),
      );
    }

    final categories = categoryProvider.categories;

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      body: categories.isEmpty
          ? const Center(
              child: Text(
                'No categories added yet.',
                style: TextStyle(fontSize: 12, color: AppColors.authIcon),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.only(top: 8, bottom: 90),
              itemCount: categories.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                indent: 64,
                color: AppColors.profileDivider,
              ),
              itemBuilder: (context, index) {
                final category = categories[index];
                final isOther = category == 'Other';

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.moduleIconBackground,
                    child: const Icon(
                      Icons.category_outlined,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                  title: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.authHeading,
                    ),
                  ),
                  trailing: isOther
                      ? const Icon(
                          Icons.lock_outline,
                          color: AppColors.authIcon,
                          size: 17,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (canEdit)
                              IconButton(
                                tooltip: 'Edit category',
                                onPressed: () => _editCategory(context, index),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: AppColors.authIcon,
                                ),
                              ),
                            if (canDelete)
                              IconButton(
                                tooltip: 'Delete category',
                                onPressed: () =>
                                    _deleteCategory(context, index),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: Colors.redAccent,
                                ),
                              ),
                          ],
                        ),
                );
              },
            ),
      floatingActionButton: canCreate
          ? RegisterFab(
              label: 'New category',
              onPressed: () => _addCategory(context),
            )
          : null,
    );
  }
}
