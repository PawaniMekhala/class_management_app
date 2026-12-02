import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../models/student_model.dart';
import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';

class StudentPaymentDetailsScreen extends StatefulWidget {
  final int instituteId;
  final StudentModel? student;
  final PaymentStudent? apiStudent;

  const StudentPaymentDetailsScreen({
    super.key,
    required this.instituteId,
    this.student,
    this.apiStudent,
  }) : assert(student != null || apiStudent != null);

  @override
  State<StudentPaymentDetailsScreen> createState() =>
      _StudentPaymentDetailsScreenState();
}

class _StudentPaymentDetailsScreenState
    extends State<StudentPaymentDetailsScreen> {
  final Set<int> _selectedIds = {};
  final Map<int, double> _amounts = {};
  final TextEditingController _cashController = TextEditingController();

  String _method = 'cash';
  bool _submitting = false;

  final Set<String> _selectedApiFeeIds = {};
  final Map<String, double> _apiAmounts = {};
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final TextEditingController _apiCashReceivedController =
      TextEditingController();

  String _apiMethod = 'Cash';

  @override
  void initState() {
    super.initState();

    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canViewModule('Payments')) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<PaymentProvider>();

      if (widget.apiStudent != null) {
        provider.loadApiStudentAccount(widget.apiStudent!.studentId);
      } else {
        provider.loadStudentCharges(widget.instituteId, widget.student!.id);
      }
    });
  }

  @override
  void dispose() {
    _cashController.dispose();
    _referenceController.dispose();
    _remarksController.dispose();
    _apiCashReceivedController.dispose();
    super.dispose();
  }

  String _money(double amount) =>
      amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2);

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';

  double _amountFor(PaymentCharge charge) =>
      _amounts[charge.id] ?? charge.balance;

  double _total(List<PaymentCharge> charges) {
    return charges
        .where((charge) => _selectedIds.contains(charge.id))
        .fold(0.0, (sum, charge) => sum + _amountFor(charge));
  }

  List<Map<String, dynamic>> _allocateCashAcrossFees(
    List<PaymentOpenFee> selectedFees,
    double cashAmount,
  ) {
    double remaining = cashAmount;
    final lines = <Map<String, dynamic>>[];

    for (final fee in selectedFees) {
      if (remaining <= 0) break;

      final allocation = remaining < fee.balance ? remaining : fee.balance;

      if (allocation > 0) {
        lines.add({'studentFeeId': fee.id, 'amount': allocation});

        remaining -= allocation;
      }
    }

    return lines;
  }

  void _toggleApiFee(PaymentOpenFee fee, bool selected) {
    setState(() {
      if (selected) {
        _selectedApiFeeIds.add(fee.id);
        _apiAmounts[fee.id] = fee.balance;
      } else {
        _selectedApiFeeIds.remove(fee.id);
        _apiAmounts.remove(fee.id);
      }
    });
  }

  Future<void> _collectApiPayment(List<PaymentOpenFee> fees) async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Payments',
    )) {
      _showMessage('You do not have permission to collect payments.');
      return;
    }
    final provider = context.read<PaymentProvider>();

    if (provider.isApiCollecting) return;

    final selected = fees
        .where((fee) => _selectedApiFeeIds.contains(fee.id))
        .toList();

    if (selected.isEmpty) {
      _showMessage('Please select at least one outstanding fee.');
      return;
    }

    double total;

    final received = double.tryParse(_apiCashReceivedController.text.trim());

    final availableBalance = selected.fold<double>(
      0,
      (sum, fee) => sum + fee.balance,
    );

    if (received == null ||
        !received.isFinite ||
        received <= 0 ||
        received > availableBalance ||
        (received * 100).roundToDouble() != received * 100) {
      _showMessage(
        'Enter a valid payment amount from Rs. 0.01 to '
        'Rs. ${_money(availableBalance)}.',
      );
      return;
    }

    total = received;

    if (_apiMethod != 'Cash' && _referenceController.text.trim().isEmpty) {
      _showMessage('Please enter the payment reference number.');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm payment'),
        content: Text(
          'Collect Rs. ${_money(total)} from '
          '${widget.apiStudent!.fullName} by $_apiMethod?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final lines = _allocateCashAcrossFees(selected, total);

      final receipt = await provider.collectApiPayment(
        studentId: widget.apiStudent!.studentId,
        method: _apiMethod,
        reference: _referenceController.text.trim().isEmpty
            ? null
            : _referenceController.text.trim(),
        remarks: _remarksController.text.trim().isEmpty
            ? null
            : _remarksController.text.trim(),
        lines: lines,
      );

      if (!mounted) return;

      setState(() {
        _selectedApiFeeIds.clear();
        _apiAmounts.clear();
        _referenceController.clear();
        _remarksController.clear();
        _apiCashReceivedController.clear();
      });

      final receiptNumber = receipt['receiptNo'] ?? receipt['receiptNumber'];

      _showMessage(
        receiptNumber != null
            ? 'Payment collected successfully. Receipt: $receiptNumber'
            : 'Payment collected successfully.',
      );
    } catch (error) {
      if (mounted) {
        _showMessage('Payment failed: $error');
      }
    }
  }

  Future<void> _showMessage(
    String message, {
    AppMessageType type = AppMessageType.info,
    String title = 'Notification',
  }) async {
    if (!mounted) return;

    await AppMessageDialog.show(
      context,
      title: title,
      message: message,
      type: type,
    );
  }

  double _amountForDemo(PaymentCharge charge) =>
      _amounts[charge.id] ?? charge.balance;

  void _toggleCharge(PaymentCharge charge, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(charge.id);
        _amounts[charge.id] = charge.balance;
      } else {
        _selectedIds.remove(charge.id);
        _amounts.remove(charge.id);
      }
    });
  }

  void _selectAll(List<PaymentCharge> charges) {
    final allSelected = charges.every(
      (charge) => _selectedIds.contains(charge.id),
    );

    setState(() {
      if (allSelected) {
        _selectedIds.clear();
        _amounts.clear();
      } else {
        for (final charge in charges) {
          _selectedIds.add(charge.id);
          _amounts[charge.id] = charge.balance;
        }
      }
    });
  }

  Future<void> _editAmount(PaymentCharge charge) async {
    final controller = TextEditingController(
      text: _money(_amountForDemo(charge)),
    );

    final amount = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Partial payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Available balance: Rs. ${_money(charge.balance)}'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Amount to collect',
                prefixText: 'Rs. ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text.trim());

              if (value == null ||
                  !value.isFinite ||
                  value <= 0 ||
                  value > charge.balance ||
                  (value * 100).roundToDouble() != value * 100) {
                AppMessageDialog.show(
                  dialogContext,
                  title: 'Invalid Amount',
                  message:
                      'Enter an amount from Rs. 0.01 to '
                      'Rs. ${_money(charge.balance)} '
                      'with at most 2 decimal places.',
                  type: AppMessageType.warning,
                );
                return;
              }

              Navigator.pop(dialogContext, value);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (amount != null && mounted) {
      setState(() {
        _selectedIds.add(charge.id);
        _amounts[charge.id] = amount;
      });
    }
  }

  Future<void> _collect(List<PaymentCharge> charges) async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Payments',
    )) {
      _showMessage('You do not have permission to collect payments.');
      return;
    }
    if (_submitting) return;

    final selected = charges
        .where((charge) => _selectedIds.contains(charge.id))
        .toList();

    if (selected.isEmpty) return;

    final total = _total(charges);

    if (_method == 'cash' && _cashController.text.trim().isNotEmpty) {
      final received = double.tryParse(_cashController.text.trim());

      if (received == null || !received.isFinite || received < total) {
        _showMessage('Cash received must cover the total.');
        return;
      }
    }

    if (_method != 'cash') {
      _showMessage(
        'Only demo cash collection is enabled. '
        'Other methods need payment confirmation.',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm payment'),
        content: Text(
          'Collect Rs. ${_money(total)} from '
          '${widget.student!.name} by cash?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _submitting = true);

    try {
      final payment = await context.read<PaymentProvider>().collect(
        instituteId: widget.instituteId,
        studentId: widget.student!.id,
        method: _method,
        allocations: selected
            .map(
              (charge) => PaymentAllocation(
                chargeId: charge.id,
                amount: _amountForDemo(charge),
              ),
            )
            .toList(),
      );

      if (!mounted) return;

      setState(() {
        _selectedIds.clear();
        _amounts.clear();
        _cashController.clear();
      });

      await _showMessage(
        'Payment saved. Receipt: ${payment.receiptNumber}',
        type: AppMessageType.success,
        title: 'Payment Successful',
      );
    } catch (error) {
      if (mounted) _showMessage('Payment failed: $error');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _summaryBox(String title, double amount) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
            ),
            const SizedBox(height: 5),
            Text(
              'Rs. ${_money(amount)}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chargeCard(PaymentCharge charge) {
    final selected = _selectedIds.contains(charge.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? AppColors.moduleIconBackground : Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  charge.className,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
              ),
              Checkbox(
                value: selected,
                activeColor: AppColors.primary,
                onChanged:
                    context.read<SelectedInstituteProvider>().canCreateModule(
                      'Payments',
                    )
                    ? (value) => _toggleCharge(charge, value ?? false)
                    : null,
              ),
            ],
          ),
          Text(
            charge.description,
            style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
          ),
          const SizedBox(height: 5),
          Text(
            'Charged: Rs. ${_money(charge.originalAmount)}'
            ' · Paid: Rs. ${_money(charge.paidAmount)}'
            ' · Balance: Rs. ${_money(charge.balance)}',
            style: const TextStyle(fontSize: 11, color: Colors.redAccent),
          ),
          if (charge.discountAmount > 0) ...[
            const SizedBox(height: 4),
            Text(
              '${charge.discountDescription ?? 'Discount'}: '
              '- Rs. ${_money(charge.discountAmount)}',
              style: const TextStyle(fontSize: 11, color: Colors.teal),
            ),
          ],
          if (charge.tuteDescription != null) ...[
            const SizedBox(height: 5),
            Text(
              'Tutes to collect: ${charge.tuteDescription}',
              style: const TextStyle(fontSize: 11, color: Colors.orange),
            ),
          ],
          if (charge.isOverdue) ...[
            const SizedBox(height: 5),
            Text(
              'Overdue since ${_date(charge.dueDate)}',
              style: const TextStyle(fontSize: 11, color: Colors.redAccent),
            ),
          ],
          if (selected) ...[
            const Divider(),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Amount to collect',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
                TextButton(
                  onPressed: () => _editAmount(charge),
                  child: Text('Rs. ${_money(_amountForDemo(charge))} · Edit'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _paymentMethodSelector() {
    const methods = [
      ('cash', 'Cash'),
      ('card', 'Card'),
      ('bank_transfer', 'Bank transfer'),
      ('online', 'Online'),
    ];

    return Row(
      children: methods.map((entry) {
        final selected = _method == entry.$1;

        return Expanded(
          child: InkWell(
            onTap: () => setState(() => _method = entry.$1),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.white,
                border: Border.all(color: AppColors.profileDivider),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(
                entry.$2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  color: selected ? Colors.white : AppColors.authHeading,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _apiFeeCard(PaymentOpenFee fee) {
    final selected = _selectedApiFeeIds.contains(fee.id);

    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        child: Column(
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              value: selected,
              onChanged:
                  context.read<SelectedInstituteProvider>().canCreateModule(
                    'Payments',
                  )
                  ? (value) => _toggleApiFee(fee, value ?? false)
                  : null,
              title: Text(
                fee.description,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                '${fee.feeType}'
                '${fee.className == null ? '' : ' · ${fee.className}'}\n'
                'Due date: ${fee.dueDate}\n'
                'Status: ${fee.status}',
                style: const TextStyle(fontSize: 11),
              ),
              secondary: Text(
                'Rs. ${_money(fee.balance)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: fee.isOverdue ? Colors.red : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _apiCollectionPanel(
    PaymentProvider provider,
    List<PaymentOpenFee> fees,
  ) {
    final selected = fees
        .where((fee) => _selectedApiFeeIds.contains(fee.id))
        .toList();

    final enteredAmount = double.tryParse(
      _apiCashReceivedController.text.trim(),
    );

    final total = enteredAmount ?? 0;

    final availableBalance = selected.fold<double>(
      0,
      (sum, fee) => sum + fee.balance,
    );

    final canCollect =
        selected.isNotEmpty &&
        enteredAmount != null &&
        enteredAmount.isFinite &&
        enteredAmount > 0 &&
        enteredAmount <= availableBalance &&
        (enteredAmount * 100).roundToDouble() == enteredAmount * 100 &&
        (_apiMethod == 'Cash' || _referenceController.text.trim().isNotEmpty);

    const methods = [
      'Cash',
      'Card',
      'BankTransfer',
      'Online',
      'Cheque',
      'Other',
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        color: AppColors.profileBackground,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Selected fees: ${selected.length}  ·  Total: Rs. ${_money(total)}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _apiMethod,
              decoration: const InputDecoration(
                labelText: 'Payment method',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
              items: methods
                  .map(
                    (method) => DropdownMenuItem(
                      value: method,
                      child: Text(
                        method == 'BankTransfer' ? 'Bank Transfer' : method,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: provider.isApiCollecting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _apiMethod = value);
                      }
                    },
            ),
            ...[
              const SizedBox(height: 9),
              TextField(
                controller: _apiCashReceivedController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: _apiMethod == 'Cash'
                      ? 'Cash received / Amount to collect'
                      : 'Payment amount',
                  prefixText: 'Rs. ',
                  hintText: 'Enter the amount paid by the student',
                  filled: true,
                  fillColor: Colors.white,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (enteredAmount != null && enteredAmount > availableBalance)
                const Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Text(
                    'Amount cannot exceed the selected fees balance.',
                    style: TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              if (_apiMethod != 'Cash') ...[
                const SizedBox(height: 9),
                TextField(
                  controller: _referenceController,
                  decoration: const InputDecoration(
                    labelText: 'Payment reference number *',
                    hintText: 'Enter transaction/reference number',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],

              const SizedBox(height: 9),
              TextField(
                controller: _remarksController,
                decoration: const InputDecoration(
                  labelText: 'Remarks (optional)',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: !canCollect || provider.isApiCollecting
                      ? null
                      : () => _collectApiPayment(fees),
                  icon: provider.isApiCollecting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.payments_outlined, size: 18),
                  label: Text(
                    provider.isApiCollecting
                        ? 'Processing payment...'
                        : selected.isEmpty
                        ? 'Select fees to collect'
                        : 'Collect Rs. ${_money(total)}',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.profileDivider,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildApiAccount(PaymentProvider provider) {
    final student = widget.apiStudent!;
    final account = provider.apiStudentAccount;

    if (provider.isApiAccountLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (provider.apiAccountError != null) {
      return Scaffold(
        appBar: AppBar(title: Text(student.fullName)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(provider.apiAccountError!),
          ),
        ),
      );
    }

    if (account == null) {
      return Scaffold(
        appBar: AppBar(title: Text(student.fullName)),
        body: const Center(child: Text('No account information available.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: Text(student.fullName, style: const TextStyle(fontSize: 16)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text('Student No: ${account.studentNo}'),
                        Text('Student Code: ${account.studentCode}'),
                        Text('Mobile: ${account.mobile}'),
                        if (student.gradeName != null)
                          Text('Grade: ${student.gradeName}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _summaryBox('Total due', account.totalDue),
                    const SizedBox(width: 8),
                    _summaryBox('Overdue', account.overdueAmount),
                  ],
                ),
                const SizedBox(height: 20),

                const Text(
                  'Classes',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
                const SizedBox(height: 8),

                if (account.enrollments.isEmpty)
                  const Text('No enrollments available.'),

                ...account.enrollments.map(
                  (enrollment) => Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          enrollment.className,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.authHeading,
                          ),
                        ),
                        const SizedBox(height: 3),

                        Text(
                          '${enrollment.planName} · '
                          '${enrollment.currentPeriod} · '
                          '${enrollment.currentPeriodStatus}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.authIcon,
                          ),
                        ),
                        const SizedBox(height: 5),

                        Text(
                          'Charged: Rs. ${_money(enrollment.charged)}'
                          ' · Paid: Rs. ${_money(enrollment.paid)}'
                          ' · Balance: Rs. ${_money(enrollment.balance)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.redAccent,
                          ),
                        ),

                        if (enrollment.pendingTutes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Pending tutes: ${enrollment.pendingTutes.length}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Outstanding fees',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.authHeading,
                      ),
                    ),
                    if (account.openFees.isNotEmpty)
                      TextButton(
                        onPressed: provider.isApiCollecting
                            ? null
                            : () {
                                final allSelected = account.openFees.every(
                                  (fee) => _selectedApiFeeIds.contains(fee.id),
                                );

                                setState(() {
                                  if (allSelected) {
                                    _selectedApiFeeIds.clear();
                                    _apiAmounts.clear();
                                  } else {
                                    for (final fee in account.openFees) {
                                      _selectedApiFeeIds.add(fee.id);
                                      _apiAmounts[fee.id] = fee.balance;
                                    }
                                  }
                                });
                              },
                        child: const Text('Select all'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (account.openFees.isEmpty)
                  const Text('No outstanding fees.'),
                ...account.openFees.map(_apiFeeCard),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (account.openFees.isNotEmpty &&
              context.watch<SelectedInstituteProvider>().canCreateModule(
                'Payments',
              ))
            _apiCollectionPanel(provider, account.openFees),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();
    final canViewPayments = permissions.canViewModule('Payments');
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        if (!canViewPayments) {
          return const Scaffold(
            body: Center(
              child: Text(
                'You do not have permission to view payment details.',
              ),
            ),
          );
        }
        if (widget.apiStudent != null) {
          return _buildApiAccount(provider);
        }

        final unpaid = provider.unpaidCharges;
        final total = _total(unpaid);
        final validSelection = unpaid.any(
          (charge) => _selectedIds.contains(charge.id),
        );

        return Scaffold(
          backgroundColor: AppColors.profileBackground,
          appBar: AppBar(
            backgroundColor: AppColors.profileBackground,
            foregroundColor: AppColors.authHeading,
            title: Text(
              widget.student!.name,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          body: provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : provider.errorMessage != null
              ? Center(child: Text(provider.errorMessage!))
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.student!.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${widget.student!.studentCode}'
                                  ' · ${widget.student!.grade}'
                                  '${widget.student!.mobile == null ? '' : ' · ${widget.student!.mobile}'}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.authIcon,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _summaryBox('Total due', provider.totalDue),
                              const SizedBox(width: 5),
                              _summaryBox('Overdue', provider.overdue),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Classes and charges',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (provider.charges.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'No charges are available for this student.',
                              ),
                            ),
                          ...provider.charges.map(_chargeCard),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Unpaid charges',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextButton(
                                onPressed: unpaid.isEmpty
                                    ? null
                                    : () => _selectAll(unpaid),
                                child: const Text('Select all due'),
                              ),
                            ],
                          ),
                          if (unpaid.isEmpty)
                            const Text(
                              'No outstanding charges.',
                              style: TextStyle(color: AppColors.authIcon),
                            ),
                          ...unpaid.map((charge) {
                            final selected = _selectedIds.contains(charge.id);

                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              activeColor: AppColors.primary,
                              value: selected,
                              onChanged: (value) =>
                                  _toggleCharge(charge, value ?? false),
                              title: Text(
                                charge.className,
                                style: const TextStyle(fontSize: 12),
                              ),
                              subtitle: Text(
                                '${charge.description}\n'
                                'Rs. ${_money(charge.balance)}'
                                '${selected ? ' · Collect Rs. ${_money(_amountForDemo(charge))}' : ''}',
                                style: const TextStyle(fontSize: 11),
                              ),
                              secondary: selected
                                  ? IconButton(
                                      tooltip: 'Partial payment',
                                      onPressed: () => _editAmount(charge),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                      ),
                                    )
                                  : null,
                            );
                          }),
                          if (validSelection) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: AppColors.moduleIconBackground,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Selected (${_selectedIds.length})',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(height: 8),
                                  ...unpaid
                                      .where(
                                        (charge) =>
                                            _selectedIds.contains(charge.id),
                                      )
                                      .map(
                                        (charge) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 6,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  charge.className,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                'Rs. ${_money(_amountForDemo(charge))}',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total to collect',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'Rs. ${_money(total)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),

                    if (context
                        .watch<SelectedInstituteProvider>()
                        .canCreateModule('Payments'))
                      SafeArea(
                        top: false,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                          color: AppColors.profileBackground,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _paymentMethodSelector(),
                              const SizedBox(height: 9),
                              if (_method == 'cash')
                                TextField(
                                  controller: _cashController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  decoration: InputDecoration(
                                    hintText: 'Cash received (optional)',
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                )
                              else
                                const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Text(
                                    'Payment confirmation integration '
                                    'is required for this method.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.authIcon,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 9),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton.icon(
                                  onPressed:
                                      !validSelection ||
                                          _submitting ||
                                          provider.isCollecting ||
                                          _method != 'cash'
                                      ? null
                                      : () => _collect(unpaid),
                                  icon: const Icon(
                                    Icons.payments_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _submitting
                                        ? 'Processing...'
                                        : validSelection
                                        ? 'Collect Rs. ${_money(total)}'
                                        : 'Select charges to collect',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        AppColors.profileDivider,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}
