import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:file_saver/file_saver.dart';

import '../../core/services/expense_service.dart';
import '../../providers/selected_institute_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';

class ExpenseReportsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> expenses;

  const ExpenseReportsScreen({super.key, required this.expenses});

  @override
  State<ExpenseReportsScreen> createState() => _ExpenseReportsScreenState();
}

class _ExpenseReportsScreenState extends State<ExpenseReportsScreen> {
  String _selectedFilter = 'All dates';
  DateTime? _startDate;
  DateTime? _endDate;

  Map<String, dynamic>? _apiReport;
  bool _isLoadingReport = true;
  String? _reportError;

  @override
  void initState() {
    super.initState();
    _loadExpenseReport();
  }

  Future<void> _loadExpenseReport() async {
    try {
      final report = await ExpenseService().getExpenseReport();
      debugPrint('EXPENSE REPORT API RESPONSE: $report');

      if (!mounted) return;

      setState(() {
        _apiReport = report;
        _isLoadingReport = false;
        _reportError = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingReport = false;
        _reportError = e.toString();
      });
    }
  }

  DateTime? _parseExpenseDate(dynamic value) {
    if (value is DateTime) return value;

    if (value == null) return null;

    final dateString = value.toString().trim();

    final parsedDate = DateTime.tryParse(dateString);
    if (parsedDate != null) return parsedDate;

    final parts = dateString.split(' ');

    if (parts.length != 3) return null;

    const months = {
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };

    final day = int.tryParse(parts[0]);
    final month = months[parts[1].toLowerCase().substring(0, 3)];
    final year = int.tryParse(parts[2]);

    if (day == null || month == null || year == null) return null;

    return DateTime(year, month, day);
  }

  double _amount(Map<String, dynamic> expense) {
    return (expense['amount'] as num?)?.toDouble() ?? 0;
  }

  String _formatAmount(double amount) {
    return 'Rs. ${amount.toStringAsFixed(2)}';
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  List<Map<String, dynamic>> _getFilteredExpenses() {
    final now = DateTime.now();

    return widget.expenses.where((expense) {
      final date = _parseExpenseDate(expense['date']);

      if (date == null) return false;

      final expenseDate = DateTime(date.year, date.month, date.day);

      switch (_selectedFilter) {
        case 'Today':
          return expenseDate == DateTime(now.year, now.month, now.day);

        case 'This week':
          final startOfWeek = DateTime(
            now.year,
            now.month,
            now.day,
          ).subtract(Duration(days: now.weekday - 1));

          final endOfWeek = startOfWeek.add(const Duration(days: 7));

          return !expenseDate.isBefore(startOfWeek) &&
              expenseDate.isBefore(endOfWeek);

        case 'This month':
          return date.year == now.year && date.month == now.month;

        case 'Custom':
          if (_startDate == null || _endDate == null) {
            return false;
          }

          final start = DateTime(
            _startDate!.year,
            _startDate!.month,
            _startDate!.day,
          );

          final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);

          return !expenseDate.isBefore(start) && !expenseDate.isAfter(end);

        default:
          return true;
      }
    }).toList();
  }

  Future<void> _selectCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked == null || !mounted) return;

    setState(() {
      _selectedFilter = 'Custom';
      _startDate = picked.start;
      _endDate = picked.end;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredExpenses = _getFilteredExpenses();

    final localTotalExpenses = filteredExpenses.fold<double>(
      0,
      (total, expense) => total + _amount(expense),
    );

    final localAverageExpense = filteredExpenses.isEmpty
        ? 0.0
        : localTotalExpenses / filteredExpenses.length;

    final useApiReport = _selectedFilter == 'All dates' && _apiReport != null;

    final totalExpenses = useApiReport
        ? (_apiReport!['totalExpenses'] as num?)?.toDouble() ??
              localTotalExpenses
        : localTotalExpenses;

    final expenseRecordCount = useApiReport
        ? (_apiReport!['expenseRecords'] as num?)?.toInt() ??
              filteredExpenses.length
        : filteredExpenses.length;

    final averageExpense = useApiReport
        ? (_apiReport!['averageExpense'] as num?)?.toDouble() ??
              localAverageExpense
        : localAverageExpense;

    final hasFilteredExpenses = expenseRecordCount > 0;

    // Calculate category totals.
    final Map<String, double> categoryTotals = {};

    final apiCategoryData = _apiReport?['byCategory'];

    final useApiCategories =
        _selectedFilter == 'All dates' && apiCategoryData is List;

    if (useApiCategories) {
      for (final item in apiCategoryData) {
        if (item is! Map) continue;

        final category = item['name']?.toString() ?? 'Other';
        final amount = (item['amount'] as num?)?.toDouble() ?? 0;

        categoryTotals[category] = amount;
      }
    } else {
      for (final expense in filteredExpenses) {
        final category = expense['category']?.toString() ?? 'Other';

        categoryTotals[category] =
            (categoryTotals[category] ?? 0) + _amount(expense);
      }
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Calculate monthly totals and record counts.
    final Map<String, double> monthlyTotals = {};
    final Map<String, int> monthlyRecordCounts = {};

    final apiMonthData = _apiReport?['byMonth'];

    final useApiMonths = _selectedFilter == 'All dates' && apiMonthData is List;

    if (useApiMonths) {
      for (final item in apiMonthData) {
        if (item is! Map) continue;

        final year = (item['year'] as num?)?.toInt();
        final month = (item['month'] as num?)?.toInt();

        if (year == null || month == null) continue;

        final key = '$year-${month.toString().padLeft(2, '0')}';

        monthlyTotals[key] = (item['amount'] as num?)?.toDouble() ?? 0;

        monthlyRecordCounts[key] = (item['records'] as num?)?.toInt() ?? 0;
      }
    } else {
      for (final expense in filteredExpenses) {
        final date = _parseExpenseDate(expense['date']);

        if (date == null) continue;

        final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';

        monthlyTotals[key] = (monthlyTotals[key] ?? 0) + _amount(expense);

        monthlyRecordCounts[key] = (monthlyRecordCounts[key] ?? 0) + 1;
      }
    }

    final sortedMonths = monthlyTotals.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    // Sort recent expenses.
    final apiRecentData = _apiReport?['recent'];

    final useApiRecent =
        _selectedFilter == 'All dates' && apiRecentData is List;

    final List<Map<String, dynamic>> recentExpenses;

    if (useApiRecent) {
      recentExpenses = apiRecentData
          .whereType<Map>()
          .map((expense) => Map<String, dynamic>.from(expense))
          .toList();
    } else {
      recentExpenses = List<Map<String, dynamic>>.from(filteredExpenses)
        ..sort((a, b) {
          final dateA = _parseExpenseDate(a['date']);
          final dateB = _parseExpenseDate(b['date']);

          if (dateA == null && dateB == null) return 0;
          if (dateA == null) return 1;
          if (dateB == null) return -1;

          return dateB.compareTo(dateA);
        });
    }

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      body: _isLoadingReport
          ? const Center(child: CircularProgressIndicator())
          : _reportError != null && _apiReport == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 42,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load expense report.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _reportError!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          _isLoadingReport = true;
                          _reportError = null;
                        });
                        _loadExpenseReport();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filter by Date',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authHeading,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () => _downloadExpenseReport(),
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('Export PDF'),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...['All dates', 'Today', 'This week', 'This month'].map((
                        filter,
                      ) {
                        return ChoiceChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (_) {
                            setState(() {
                              _selectedFilter = filter;
                              _startDate = null;
                              _endDate = null;
                            });
                          },
                        );
                      }),

                      FilterChip(
                        avatar: const Icon(Icons.date_range, size: 17),
                        label: const Text('Custom range'),
                        selected: _selectedFilter == 'Custom',
                        onSelected: (_) => _selectCustomDateRange(),
                      ),
                    ],
                  ),

                  if (_selectedFilter == 'Custom' &&
                      _startDate != null &&
                      _endDate != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                      ' - '
                      '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.authIcon,
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  const Text(
                    'Expense Summary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authHeading,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Four summary cards.
                  Row(
                    children: [
                      Expanded(
                        child: _summaryCard(
                          title: 'Total expenses',
                          amount: totalExpenses,
                          icon: Icons.account_balance_wallet_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _summaryCard(
                          title: _selectedFilter == 'All dates'
                              ? 'All time'
                              : _selectedFilter == 'Custom'
                              ? 'Custom range'
                              : _selectedFilter,
                          amount: totalExpenses,
                          icon: Icons.calendar_month_outlined,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _summaryCard(
                          title: 'Expense records',
                          amount: expenseRecordCount.toDouble(),
                          icon: Icons.receipt_long_outlined,
                          isCount: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _summaryCard(
                          title: 'Average expense',
                          amount: averageExpense,
                          icon: Icons.calculate_outlined,
                        ),
                      ),
                    ],
                  ),

                  if (!hasFilteredExpenses) ...[
                    const SizedBox(height: 12),
                    _reportCard(
                      child: _emptyMessage(
                        'No expenses found for the selected date range.',
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Category breakdown.
                  const Text(
                    'Expense Breakdown by Category',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authHeading,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _reportCard(
                    child: sortedCategories.isEmpty
                        ? _emptyMessage('No category records available.')
                        : Column(
                            children: sortedCategories.map((entry) {
                              final percentage = totalExpenses > 0
                                  ? entry.value / totalExpenses
                                  : 0.0;

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            entry.key,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.authHeading,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          _formatAmount(entry.value),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.authHeading,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 7),

                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: LinearProgressIndicator(
                                        value: percentage,
                                        minHeight: 8,
                                        backgroundColor:
                                            AppColors.profileDivider,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              AppColors.primary,
                                            ),
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      '${(percentage * 100).toStringAsFixed(1)}%',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: AppColors.authIcon,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),

                  const SizedBox(height: 24),

                  // Monthly expense history.
                  const Text(
                    'Monthly Expense History',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authHeading,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _reportCard(
                    child: sortedMonths.isEmpty
                        ? _emptyMessage('No monthly records available.')
                        : Column(
                            children: sortedMonths.map((entry) {
                              final parts = entry.key.split('-');
                              final year = int.parse(parts[0]);
                              final month = int.parse(parts[1]);

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),

                                    const SizedBox(width: 10),

                                    Expanded(
                                      child: Text(
                                        '${_monthName(month)} $year',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.authHeading,
                                        ),
                                      ),
                                    ),

                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          _formatAmount(entry.value),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.authHeading,
                                          ),
                                        ),

                                        const SizedBox(height: 3),

                                        Text(
                                          '${monthlyRecordCounts[entry.key] ?? 0} records',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.authIcon,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),

                  const SizedBox(height: 24),

                  // Recent expenses.
                  const Text(
                    'Recent Expenses',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authHeading,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _reportCard(
                    child: recentExpenses.isEmpty
                        ? _emptyMessage('No recent expenses available.')
                        : Column(
                            children: recentExpenses.take(5).map((expense) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 17,
                                      backgroundColor:
                                          AppColors.moduleIconBackground,
                                      child: const Icon(
                                        Icons.receipt_long_outlined,
                                        size: 17,
                                        color: AppColors.primary,
                                      ),
                                    ),

                                    const SizedBox(width: 10),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            expense['name']?.toString() ??
                                                expense['description']
                                                    ?.toString() ??
                                                '-',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.authHeading,
                                            ),
                                          ),

                                          const SizedBox(height: 3),

                                          Text(
                                            '${expense['category'] ?? expense['categoryName'] ?? '-'} · '
                                            '${expense['date'] ?? expense['expenseDate'] ?? '-'}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: AppColors.authIcon,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 6),

                                    Text(
                                      _formatAmount(_amount(expense)),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.authHeading,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _downloadExpenseReport() async {
    try {
      final filteredExpenses = _getFilteredExpenses();

      if (filteredExpenses.isEmpty) {
        AppMessageDialog.show(
          context,
          title: 'No Expenses',
          message:
              'There are no expenses available for the selected date range.',
          type: AppMessageType.info,
        );
        return;
      }

      final institute = context
          .read<SelectedInstituteProvider>()
          .selectedInstitute;

      final useApiReport = _selectedFilter == 'All dates' && _apiReport != null;

      final localTotalExpenses = filteredExpenses.fold<double>(
        0,
        (total, expense) => total + _amount(expense),
      );

      final totalExpenses = useApiReport
          ? (_apiReport!['totalExpenses'] as num?)?.toDouble() ??
                localTotalExpenses
          : localTotalExpenses;

      final expenseRecordCount = useApiReport
          ? (_apiReport!['expenseRecords'] as num?)?.toInt() ??
                filteredExpenses.length
          : filteredExpenses.length;

      final averageExpense = useApiReport
          ? (_apiReport!['averageExpense'] as num?)?.toDouble() ??
                (filteredExpenses.isEmpty
                    ? 0.0
                    : localTotalExpenses / filteredExpenses.length)
          : (filteredExpenses.isEmpty
                ? 0.0
                : localTotalExpenses / filteredExpenses.length);

      // Category totals.
      final Map<String, double> categoryTotals = {};

      final apiCategoryData = _apiReport?['byCategory'];

      if (useApiReport && apiCategoryData is List) {
        for (final item in apiCategoryData) {
          if (item is! Map) continue;

          final category = item['name']?.toString() ?? 'Other';
          final amount = (item['amount'] as num?)?.toDouble() ?? 0;

          categoryTotals[category] = amount;
        }
      } else {
        for (final expense in filteredExpenses) {
          final category = expense['category']?.toString() ?? 'Other';

          categoryTotals[category] =
              (categoryTotals[category] ?? 0) + _amount(expense);
        }
      }

      final sortedCategories = categoryTotals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Monthly totals.
      final Map<String, double> monthlyTotals = {};
      final Map<String, int> monthlyCounts = {};

      final apiMonthData = _apiReport?['byMonth'];

      if (useApiReport && apiMonthData is List) {
        for (final item in apiMonthData) {
          if (item is! Map) continue;

          final year = (item['year'] as num?)?.toInt();
          final month = (item['month'] as num?)?.toInt();

          if (year == null || month == null) continue;

          final key = '$year-${month.toString().padLeft(2, '0')}';

          monthlyTotals[key] = (item['amount'] as num?)?.toDouble() ?? 0;

          monthlyCounts[key] = (item['records'] as num?)?.toInt() ?? 0;
        }
      } else {
        for (final expense in filteredExpenses) {
          final date = _parseExpenseDate(expense['date']);

          if (date == null) continue;

          final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';

          monthlyTotals[key] = (monthlyTotals[key] ?? 0) + _amount(expense);
          monthlyCounts[key] = (monthlyCounts[key] ?? 0) + 1;
        }
      }

      final sortedMonths = monthlyTotals.entries.toList()
        ..sort((a, b) => b.key.compareTo(a.key));

      // Recent expenses.
      final apiRecentData = _apiReport?['recent'];

      final List<Map<String, dynamic>> recentExpenses;

      if (useApiReport && apiRecentData is List) {
        recentExpenses = apiRecentData
            .whereType<Map>()
            .map((expense) => Map<String, dynamic>.from(expense))
            .toList();
      } else {
        recentExpenses = List<Map<String, dynamic>>.from(filteredExpenses)
          ..sort((a, b) {
            final dateA = _parseExpenseDate(a['date']);
            final dateB = _parseExpenseDate(b['date']);

            if (dateA == null && dateB == null) return 0;
            if (dateA == null) return 1;
            if (dateB == null) return -1;

            return dateB.compareTo(dateA);
          });
      }

      String periodLabel;

      if (_selectedFilter == 'Custom' &&
          _startDate != null &&
          _endDate != null) {
        periodLabel =
            '${_formatReportDate(_startDate!)} - '
            '${_formatReportDate(_endDate!)}';
      } else {
        periodLabel = _selectedFilter;
      }

      final generatedDate = _formatReportDate(DateTime.now());

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(35),
          build: (pdfContext) => [
            pw.Center(
              child: pw.Text(
                'EXPENSE REPORT',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            pw.SizedBox(height: 12),

            pw.Center(
              child: pw.Text(
                institute.name,
                style: pw.TextStyle(
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),

            if (institute.company.isNotEmpty)
              pw.Center(child: pw.Text(institute.company)),

            pw.SizedBox(height: 8),

            pw.Center(
              child: pw.Text(
                'Generated: $generatedDate',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),

            pw.SizedBox(height: 18),
            pw.Divider(),

            pw.Text(
              'REPORT PERIOD',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 6),
            pw.Text(periodLabel),

            pw.SizedBox(height: 18),

            pw.Text(
              'EXPENSE SUMMARY',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 8),

            _pdfReportRow(
              'Total expenses',
              'LKR ${totalExpenses.toStringAsFixed(2)}',
              bold: true,
            ),

            _pdfReportRow('Number of records', expenseRecordCount.toString()),

            _pdfReportRow(
              'Average expense',
              'LKR ${averageExpense.toStringAsFixed(2)}',
            ),

            pw.SizedBox(height: 18),
            pw.Divider(),

            pw.Text(
              'EXPENSE BREAKDOWN BY CATEGORY',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 8),

            ...sortedCategories.map((entry) {
              final percentage = totalExpenses > 0
                  ? (entry.value / totalExpenses) * 100
                  : 0.0;

              return _pdfReportRow(
                '${entry.key} (${percentage.toStringAsFixed(1)}%)',
                'LKR ${entry.value.toStringAsFixed(2)}',
              );
            }),

            pw.SizedBox(height: 18),
            pw.Divider(),

            pw.Text(
              'MONTHLY EXPENSE HISTORY',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 8),

            ...sortedMonths.map((entry) {
              final parts = entry.key.split('-');
              final year = int.parse(parts[0]);
              final month = int.parse(parts[1]);

              return _pdfReportRow(
                '${_monthName(month)} $year '
                    '(${monthlyCounts[entry.key] ?? 0} records)',
                'LKR ${entry.value.toStringAsFixed(2)}',
              );
            }),

            pw.SizedBox(height: 18),
            pw.Divider(),

            pw.Text(
              'RECENT EXPENSE RECORDS',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),

            pw.SizedBox(height: 8),

            ...recentExpenses.take(5).map((expense) {
              final name =
                  expense['name']?.toString() ??
                  expense['description']?.toString() ??
                  '-';

              final category =
                  expense['category']?.toString() ??
                  expense['categoryName']?.toString() ??
                  '-';

              final date =
                  expense['date']?.toString() ??
                  expense['expenseDate']?.toString() ??
                  '-';

              return _pdfReportRow(
                '$name\n$category | $date',
                'LKR ${_amount(expense).toStringAsFixed(2)}',
              );
            }),

            pw.SizedBox(height: 25),
            pw.Divider(),

            pw.Center(
              child: pw.Text(
                'Expense Report',
                style: const pw.TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),
      );

      final safePeriod = _selectedFilter.replaceAll(
        RegExp(r'[^A-Za-z0-9_-]'),
        '_',
      );

      await FileSaver.instance.saveAs(
        name: 'Expense_Report_$safePeriod',
        bytes: await pdf.save(),
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
        dialogTitle: 'Save Expense Report',
      );

      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Expense report saved successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Download Failed',
        message: 'Unable to download expense report: $error',
        type: AppMessageType.error,
      );
    }
  }

  String _formatReportDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  pw.Widget _pdfReportRow(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            flex: 3,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            flex: 2,
            child: pw.Text(
              value,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required double amount,
    required IconData icon,
    bool isCount = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.profileDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 21),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
          ),

          const SizedBox(height: 5),

          Text(
            isCount ? amount.toInt().toString() : _formatAmount(amount),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.authHeading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.profileDivider),
      ),
      child: child,
    );
  }

  Widget _emptyMessage(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
        ),
      ),
    );
  }
}
