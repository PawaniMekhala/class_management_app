import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/payment_model.dart';
import '../../providers/outstanding_provider.dart';
import '../../widgets/cards/outstanding_card.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class OutstandingTab extends StatefulWidget {
  final int instituteId;

  const OutstandingTab({super.key, required this.instituteId});

  @override
  State<OutstandingTab> createState() => _OutstandingTabState();
}

class _OutstandingTabState extends State<OutstandingTab> {
  final TextEditingController _searchController = TextEditingController();

  String? _selectedClassId;
  bool _overdueOnly = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadOutstanding();
    });
  }

  void _loadOutstanding() {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Payments')) {
      return;
    }
    context.read<OutstandingProvider>().loadApiOutstanding(
      overdueOnly: _overdueOnly,
      search: _searchController.text.trim(),
      // classId: _selectedClassId,
    );
  }

  @override
  void didUpdateWidget(covariant OutstandingTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.instituteId != widget.instituteId) {
      _selectedClassId = null;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadOutstanding();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _money(double amount) {
    return amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2);
  }

  List<PaymentOutstandingItem> _filterRecords(
    List<PaymentOutstandingItem> records,
  ) {
    final query = _searchController.text.trim().toLowerCase();

    final availableClasses = records
        .map((item) => item.className)
        .whereType<String>()
        .where((name) => name.isNotEmpty)
        .toSet();

    final selectedClass = availableClasses.contains(_selectedClassId)
        ? _selectedClassId
        : null;

    return records.where((item) {
      final matchesClass =
          selectedClass == null || item.className == selectedClass;

      final matchesOverdue = !_overdueOnly || item.isOverdue;

      final matchesSearch =
          query.isEmpty ||
          item.studentName.toLowerCase().contains(query) ||
          item.studentNo.toLowerCase().contains(query) ||
          item.studentId.toLowerCase().contains(query) ||
          item.feeType.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          (item.className?.toLowerCase().contains(query) ?? false) ||
          item.mobile.toLowerCase().contains(query);

      return matchesClass && matchesOverdue && matchesSearch;
    }).toList();
  }

  Widget _classDropdown(List<PaymentOutstandingItem> records) {
    final classMap = <String, String>{};

    for (final item in records) {
      final className = item.className;

      if (className != null && className.isNotEmpty) {
        classMap[className] = className;
      }
    }

    final classes = classMap.keys.toList()..sort();

    final selectedClass = classes.contains(_selectedClassId)
        ? _selectedClassId
        : null;

    return DropdownButtonFormField<String?>(
      // key: ValueKey(_selectedClassId),
      // initialValue: _selectedClassId,
      key: ValueKey(selectedClass),
      initialValue: selectedClass,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Class',
        labelStyle: const TextStyle(fontSize: 11),
        prefixIcon: const Icon(
          Icons.groups_outlined,
          size: 19,
          color: AppColors.authIcon,
        ),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('All classes', style: TextStyle(fontSize: 12)),
        ),
        ...classes.map(
          (className) => DropdownMenuItem<String?>(
            value: className,
            child: Text(
              className,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ],
      onChanged: (value) {
        setState(() {
          _selectedClassId = value;
        });
      },
    );
  }

  Widget _summaryCard(List<PaymentOutstandingItem> records) {
    final total = records.fold<double>(0, (sum, item) => sum + item.balance);

    final studentCount = records.map((item) => item.studentId).toSet().length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.moduleIconBackground,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _overdueOnly ? 'Total overdue' : 'Total outstanding',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.authIcon,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${records.length} charges · $studentCount students',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.authIcon,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Rs. ${_money(total)}',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.authHeading,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showWaiveFeeDialog(PaymentOutstandingItem item) async {
    if (!context.read<SelectedInstituteProvider>().canApproveModule(
      'Payments',
    )) {
      AppMessageDialog.show(
        context,
        title: 'Permission Denied',
        message: 'You do not have permission to waive fees.',
        type: AppMessageType.error,
      );
      return;
    }

    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _WaiveFeeDialog(item: item, moneyFormatter: _money),
    );

    if (reason == null || reason.isEmpty || !mounted) return;

    try {
      await context.read<OutstandingProvider>().waiveApiFee(
        studentFeeId: item.id,
        reason: reason,
      );

      if (!mounted) return;

      _loadOutstanding();

      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Fee waived successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Waiver Failed',
        message: 'Unable to waive fee: $error',
        type: AppMessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();
    final canViewPayments = permissions.canViewModule('Payments');
    final canApprovePayments = permissions.canApproveModule('Payments');

    if (!canViewPayments) {
      return const Center(
        child: Text('You do not have permission to view payments.'),
      );
    }
    return Consumer<OutstandingProvider>(
      builder: (context, provider, _) {
        final records = _filterRecords(provider.apiOutstanding);

        return RefreshIndicator(
          onRefresh: () async => _loadOutstanding(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Class filter
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: _classDropdown(provider.apiOutstanding),
              ),

              // Overdue only
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Overdue only',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.authHeading,
                        ),
                      ),
                    ),
                    Switch(
                      value: _overdueOnly,
                      activeThumbColor: AppColors.primary,
                      onChanged: (value) {
                        setState(() {
                          _overdueOnly = value;
                        });
                        _loadOutstanding();
                      },
                    ),
                  ],
                ),
              ),

              // Summary
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _summaryCard(records),
              ),

              const SizedBox(height: 10),

              // Search
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) {
                    setState(() {});
                  },
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Student, number or class',
                    hintStyle: const TextStyle(
                      fontSize: 11,
                      color: AppColors.authIcon,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 19,
                      color: AppColors.authIcon,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              if (provider.isApiLoading)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (provider.apiErrorMessage != null)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    children: [
                      const Text('Unable to load outstanding payments'),
                      Text(
                        provider.apiErrorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.redAccent,
                        ),
                      ),
                      TextButton(
                        onPressed: _loadOutstanding,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else if (records.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: AppColors.primary,
                        size: 45,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No outstanding payments found',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                )
              else
                ...records.map(
                  (item) => Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      OutstandingCard(apiOutstanding: item),
                      if (canApprovePayments)
                        Padding(
                          padding: const EdgeInsets.only(right: 16, bottom: 8),
                          child: TextButton.icon(
                            onPressed: () => _showWaiveFeeDialog(item),
                            icon: const Icon(Icons.money_off, size: 17),
                            label: const Text('Waive Fee'),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.authHeading,
                              backgroundColor: AppColors.authHint,
                            ),
                          ),
                        ),
                      const Divider(height: 1, indent: 16),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WaiveFeeDialog extends StatefulWidget {
  final PaymentOutstandingItem item;
  final String Function(double) moneyFormatter;

  const _WaiveFeeDialog({required this.item, required this.moneyFormatter});

  @override
  State<_WaiveFeeDialog> createState() => _WaiveFeeDialogState();
}

class _WaiveFeeDialogState extends State<_WaiveFeeDialog> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return AlertDialog(
      title: const Text('Waive Fee'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Student: ${item.studentName}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            'Fee: ${item.description}',
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            'Outstanding: Rs. ${widget.moneyFormatter(item.balance)}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Reason for waiving',
              hintText: 'Enter the approval or waiver reason',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final value = _reasonController.text.trim();

            if (value.isNotEmpty) {
              Navigator.pop(context, value);
            }
          },
          child: const Text('Waive Fee'),
        ),
      ],
    );
  }
}
