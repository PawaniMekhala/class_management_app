import 'package:flutter/material.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/payment_service.dart';
import '../../models/payment_model.dart';
import 'receipt_details_screen.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

import 'package:provider/provider.dart';

import '../../providers/refund_provider.dart';

class ReceiptsTab extends StatefulWidget {
  final int instituteId;

  const ReceiptsTab({super.key, required this.instituteId});

  @override
  State<ReceiptsTab> createState() => _ReceiptsTabState();
}

class _ReceiptsTabState extends State<ReceiptsTab> {
  final PaymentService _paymentService = PaymentService();
  final TextEditingController _searchController = TextEditingController();

  List<PaymentReceipt> _receipts = [];

  DateTimeRange? _selectedDateRange;

  bool _loading = true;
  String? _error;
  String? _loadingReceiptId;

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Payments')) {
      if (!mounted) return;

      setState(() {
        _receipts = [];
        _loading = false;
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final now = DateTime.now();
      final from = _selectedDateRange?.start ?? DateTime(2020);
      final to = _selectedDateRange?.end ?? now;

      final receipts = await _paymentService.getAllReceipts(from: from, to: to);

      receipts.sort((a, b) {
        final dateA = DateTime.tryParse(a.paymentTime);
        final dateB = DateTime.tryParse(b.paymentTime);

        if (dateA != null && dateB != null) {
          return dateB.compareTo(dateA);
        }

        return b.paymentDate.compareTo(a.paymentDate);
      });

      if (!mounted) return;

      setState(() {
        _receipts = receipts;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  List<PaymentReceipt> get _filteredReceipts {
    final query = _searchController.text.trim().toLowerCase();

    return _receipts.where((receipt) {
      return query.isEmpty ||
          receipt.receiptNo.toLowerCase().contains(query) ||
          receipt.studentName.toLowerCase().contains(query) ||
          receipt.studentNo.toLowerCase().contains(query) ||
          receipt.studentCode.toLowerCase().contains(query) ||
          (receipt.reference?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  String _formatAmount(double amount) {
    return 'LKR ${amount.toStringAsFixed(2)}';
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();

    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _selectedDateRange,
      helpText: 'Filter receipts by date',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (range != null && mounted) {
      setState(() {
        _selectedDateRange = range;
      });

      await _loadReceipts();
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _openReceipt(PaymentReceipt receipt) async {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Payments')) {
      return;
    }
    setState(() {
      _loadingReceiptId = receipt.id;
    });

    try {
      final details = await _paymentService.getReceiptById(receipt.id);

      if (!mounted) return;

      final selectedInstituteProvider = context
          .read<SelectedInstituteProvider>();

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MultiProvider(
            providers: [
              ChangeNotifierProvider<SelectedInstituteProvider>.value(
                value: selectedInstituteProvider,
              ),
              ChangeNotifierProvider<RefundProvider>(
                create: (_) => RefundProvider(),
              ),
            ],
            child: ReceiptDetailsScreen(apiReceipt: details),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Error',
        message: 'Unable to load receipt details: $error',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingReceiptId = null;
        });
      }
    }
  }

  Widget _buildReceiptCard(PaymentReceipt receipt) {
    final isLoading = _loadingReceiptId == receipt.id;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      leading: const CircleAvatar(
        backgroundColor: AppColors.profileBackground,
        child: Icon(Icons.receipt_long_outlined, color: AppColors.primary),
      ),
      title: Text(
        receipt.studentName,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.authHeading,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${receipt.receiptNo} · ${receipt.studentNo}',
            style: const TextStyle(fontSize: 11),
          ),
          Text(
            '${receipt.paymentDate} · ${receipt.method} · ${receipt.status}',
            style: const TextStyle(fontSize: 10, color: AppColors.authIcon),
          ),
        ],
      ),
      trailing: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatAmount(receipt.amount),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.authHeading,
                  ),
                ),
                if (receipt.refundedAmount > 0)
                  Text(
                    'Refunded: ${_formatAmount(receipt.refundedAmount)}',
                    style: const TextStyle(fontSize: 9, color: Colors.red),
                  ),
              ],
            ),
      onTap: isLoading ? null : () => _openReceipt(receipt),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canViewPayments = context
        .watch<SelectedInstituteProvider>()
        .canViewModule('Payments');

    if (!canViewPayments) {
      return const Center(
        child: Text('You do not have permission to view payments.'),
      );
    }
    final filtered = _filteredReceipts;

    return RefreshIndicator(
      onRefresh: _loadReceipts,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.primary,
                  size: 19,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _selectedDateRange == null
                        ? 'All dates'
                        : '${_formatDate(_selectedDateRange!.start)}'
                              ' - '
                              '${_formatDate(_selectedDateRange!.end)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.authHeading,
                    ),
                  ),
                ),
                if (_selectedDateRange != null)
                  IconButton(
                    tooltip: 'Clear date filter',
                    onPressed: () async {
                      setState(() {
                        _selectedDateRange = null;
                      });
                      await _loadReceipts();
                    },
                    icon: const Icon(Icons.close, size: 18),
                  ),
                IconButton(
                  tooltip: 'Select date range',
                  onPressed: _selectDateRange,
                  icon: const Icon(
                    Icons.edit_calendar_outlined,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Receipt no., student, reference',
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
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  const Text('Unable to load receipts'),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _loadReceipts,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(50),
              child: Column(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 50,
                    color: AppColors.authIcon,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No receipts found',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.authHeading,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Collected payments will appear here.',
                    style: TextStyle(fontSize: 11, color: AppColors.authIcon),
                  ),
                ],
              ),
            )
          else
            ...filtered.map(
              (receipt) => Column(
                children: [
                  _buildReceiptCard(receipt),
                  const Divider(height: 1, indent: 65),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
