import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/expense_service.dart';
import '../../models/expense_model.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/selected_institute_provider.dart';
import '../../providers/expense_category_provider.dart';
import '../../widgets/buttons/register_fab.dart';
import 'add_expense_screen.dart';
import 'expense_categories_screen.dart';
import 'expense_details_screen.dart';
import 'expense_reports_screen.dart';

class ExpensesScreen extends StatelessWidget {
  final String userName;

  const ExpensesScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExpenseCategoryProvider(),
      child: _ExpensesScreenContent(userName: userName),
    );
  }
}

class _ExpensesScreenContent extends StatefulWidget {
  final String userName;

  const _ExpensesScreenContent({required this.userName});

  @override
  State<_ExpensesScreenContent> createState() => _ExpensesScreenContentState();
}

class _ExpensesScreenContentState extends State<_ExpensesScreenContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _expenses = [];

  bool _isLoadingExpenses = false;
  String? _expenseError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ExpenseCategoryProvider>().loadCategories();
        _loadExpenses();
      }
    });
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadExpenses() async {
    setState(() {
      _isLoadingExpenses = true;
      _expenseError = null;
    });

    try {
      final result = await ExpenseService().getExpenses();

      if (!mounted) return;

      setState(() {
        _expenses
          ..clear()
          ..addAll(result.map(_expenseToMap));
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _expenseError = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingExpenses = false;
        });
      }
    }
  }

  Map<String, dynamic> _expenseToMap(ExpenseModel expense) {
    return {
      'id': expense.id,
      'voucherNo': expense.voucherNo,
      'expenseCategoryId': expense.expenseCategoryId,
      'name': expense.description,
      'category': expense.categoryName,
      'amount': expense.amount,
      'date': expense.expenseDate,
      'description': expense.description,
      'method': expense.method,
      'paymentMethod': expense.method,
      'reference': expense.reference,
      'hasBill': expense.hasBill,
      'status': expense.status,
      'createdDate': expense.createdDate,
    };
  }

  Future<void> _openAddExpenseScreen() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final categoryProvider = context.read<ExpenseCategoryProvider>();

    final result = await navigator.push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: categoryProvider,
          child: const AddExpenseScreen(),
        ),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      await _loadExpenses();

      messenger.showSnackBar(
        const SnackBar(content: Text('Expense added successfully.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewExpenses = permissions.canViewModule('Expenses');
    final canCreateExpenses = permissions.canCreateModule('Expenses');

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: const Text(
          'Expenses',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.authIcon,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2.5,
          labelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Expenses'),
            Tab(text: 'Categories'),
            Tab(text: 'Reports'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildExpensesTab(canViewExpenses: canViewExpenses),
          const ExpenseCategoriesScreen(),
          ExpenseReportsScreen(expenses: _expenses),
        ],
      ),
      floatingActionButton:
          _tabController.index == 0 && canViewExpenses && canCreateExpenses
          ? RegisterFab(label: 'New expense', onPressed: _openAddExpenseScreen)
          : null,
    );
  }

  Widget _buildExpensesTab({required bool canViewExpenses}) {
    if (!canViewExpenses) {
      return const Center(
        child: Text('You do not have permission to view expenses.'),
      );
    }

    if (_isLoadingExpenses) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_expenseError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Failed to load expenses',
              style: TextStyle(fontSize: 13, color: AppColors.authHeading),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loadExpenses,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final query = _searchController.text.trim().toLowerCase();

    final filteredExpenses = _expenses.where((expense) {
      return expense['name'].toString().toLowerCase().contains(query) ||
          expense['category'].toString().toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            cursorColor: AppColors.primary,
            style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
            decoration: InputDecoration(
              hintText: 'Search expenses',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: AppColors.authIcon,
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 19,
                color: AppColors.authIcon,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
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
            ),
          ),
        ),
        Expanded(
          child: filteredExpenses.isEmpty
              ? const Center(
                  child: Text(
                    'No expenses found',
                    style: TextStyle(fontSize: 12, color: AppColors.authIcon),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 90),
                  itemCount: filteredExpenses.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    indent: 64,
                    color: AppColors.profileDivider,
                  ),
                  itemBuilder: (context, index) {
                    final expense = filteredExpenses[index];

                    return _ExpenseTile(
                      name: expense['name'].toString(),
                      category: expense['category'].toString(),
                      amount: (expense['amount'] as num).toDouble(),
                      date: expense['date'].toString(),
                      onTap: () async {
                        final selectedInstituteProvider = context
                            .read<SelectedInstituteProvider>();
                        final categoryProvider = context
                            .read<ExpenseCategoryProvider>();

                        final updatedExpense =
                            await Navigator.push<Map<String, dynamic>>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MultiProvider(
                                  providers: [
                                    ChangeNotifierProvider.value(
                                      value: categoryProvider,
                                    ),
                                    ChangeNotifierProvider.value(
                                      value: selectedInstituteProvider,
                                    ),
                                  ],
                                  child: ExpenseDetailsScreen(
                                    expense: expense,
                                    categoryProvider: categoryProvider,
                                  ),
                                ),
                              ),
                            );

                        if (updatedExpense != null && context.mounted) {
                          final expenseIndex = _expenses.indexWhere(
                            (item) => identical(item, expense),
                          );

                          if (expenseIndex != -1) {
                            if (updatedExpense['_deleted'] == true) {
                              setState(() {
                                _expenses.removeAt(expenseIndex);
                              });

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Expense deleted successfully.',
                                  ),
                                ),
                              );
                            } else {
                              setState(() {
                                _expenses[expenseIndex] = updatedExpense;
                              });
                            }
                          }
                        }
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final String name;
  final String category;
  final double amount;
  final String date;
  final VoidCallback onTap;

  const _ExpenseTile({
    required this.name,
    required this.category,
    required this.amount,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: AppColors.moduleIconBackground,
              child: const Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.authHeading,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$category · $date',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.authIcon,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Text(
              amount.toStringAsFixed(2),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.authHeading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
