import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/payment_plan_service.dart';
import '../../models/academic_payment_plan_model.dart';
import '../../providers/payment_plan_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class PaymentPlanDetailsScreen extends StatefulWidget {
  final int instituteId;
  final String? planId;

  const PaymentPlanDetailsScreen({
    super.key,
    required this.instituteId,
    this.planId,
  });

  @override
  State<PaymentPlanDetailsScreen> createState() =>
      _PaymentPlanDetailsScreenState();
}

class _PaymentPlanDetailsScreenState extends State<PaymentPlanDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = PaymentPlanService();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _description = TextEditingController();
  final _reason = TextEditingController();
  final _sessions = TextEditingController();
  final _creditExpiryDays = TextEditingController();
  final _installments = TextEditingController();
  final _customPeriod = TextEditingController();
  final _dueDayOfMonth = TextEditingController();
  final _teacherShare = TextEditingController(text: '70');
  final List<AcademicPaymentDiscountModel> _discounts = [];
  final List<TextEditingController> _installmentAmountControllers = [];
  final List<TextEditingController> _installmentDueAfterDaysControllers = [];

  AcademicPaymentPlanModel? _apiOriginal;
  String _type = 'one_time';
  String _period = 'Monthly';
  String _paymentDue = 'First week of the month';
  DateTime? _dueDate;
  bool _equalInstallments = true;
  bool _isLoading = true;
  bool _isSaving = false;

  bool get _isNew => widget.planId == null;
  bool get _typeLocked => (_apiOriginal?.classCount ?? 0) > 0;

  bool _hasScreenPermission() {
    final permissions = context.read<SelectedInstituteProvider>();

    return _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canViewModule('Academic');
  }

  bool _canModify() {
    final permissions = context.read<SelectedInstituteProvider>();

    return _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canEditModule('Academic');
  }

  static const _types = {
    'one_time': 'One-time',
    'time_based': 'Time based',
    'attendance_based': 'Attendance based',
    'installments': 'Installments',
    'other': 'Other payments',
    'free_card': 'Free card',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!_hasScreenPermission()) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }
    try {
      if (!_isNew) {
        final plan = await _service.getAcademicPaymentPlanById(widget.planId!);

        _apiOriginal = plan;

        _discounts
          ..clear()
          ..addAll(plan.discounts);

        _syncInstallmentFields(plan.installments.length);

        for (var i = 0; i < plan.installments.length; i++) {
          _installmentAmountControllers[i].text = plan.installments[i].amount
              .toStringAsFixed(2);

          _installmentDueAfterDaysControllers[i].text = plan
              .installments[i]
              .dueAfterDays
              .toString();
        }

        _name.text = plan.name;
        _amount.text = plan.fee.toStringAsFixed(2);
        _description.text = plan.description;
        _reason.text = plan.freeCardEligibility ?? '';

        _sessions.text = plan.numberOfSessions?.toString() ?? '';
        _creditExpiryDays.text = plan.creditExpiryDays?.toString() ?? '';
        _installments.text = plan.numberOfInstallments?.toString() ?? '';

        _teacherShare.text = plan.teacherSharePercent.toStringAsFixed(0);

        switch (plan.planType) {
          case 'OneTime':
            _type = 'one_time';
            break;
          case 'TimeBased':
            _type = 'time_based';
            break;
          case 'AttendanceBased':
            _type = 'attendance_based';
            break;
          case 'Installment':
            _type = 'installments';
            break;
          case 'FreeCard':
            _type = 'free_card';
            break;
          default:
            _type = 'one_time';
        }

        _period = plan.period ?? 'Monthly';

        switch (plan.dueRule) {
          case 'BeforeClass':
            _paymentDue = 'Before class';
            break;
          case 'FirstWeekOfMonth':
            _paymentDue = 'First week of the month';
            break;
          case 'SpecificDayOfMonth':
            _paymentDue = 'Specific day of the month';
            _dueDayOfMonth.text = plan.dueDayOfMonth?.toString() ?? '';
            break;
          case 'SpecificDate':
            _paymentDue = 'Specific date';
            break;
        }

        _dueDate = plan.dueDate;
      }

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      await AppMessageDialog.show(
        context,
        title: 'Error',
        message: 'Unable to load payment plan:\n$error',
        type: AppMessageType.error,
      );
    }
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 12, color: AppColors.authIcon),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _field(
    String label,
    TextEditingController controller, {
    bool requiredField = false,
    bool numeric = false,
    bool integerOnly = false,
    int lines = 1,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      maxLines: lines,
      keyboardType: numeric
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      cursorColor: AppColors.primary,
      style: const TextStyle(color: AppColors.authHeading, fontSize: 13),
      decoration: _decoration(label),
      validator: (value) {
        if (requiredField && (value == null || value.trim().isEmpty)) {
          return 'Required field';
        }
        if (numeric && requiredField) {
          if (integerOnly) {
            final number = int.tryParse(value ?? '');
            if (number == null || number <= 0) {
              return 'Enter a whole number greater than zero';
            }
          } else {
            final number = double.tryParse(value ?? '');
            if (number == null || number <= 0) {
              return 'Enter a value greater than zero';
            }
          }
        }
        return null;
      },
    );
  }

  Widget _daysAfterEnrollmentField(
    int installmentNumber,
    TextEditingController controller, {
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: TextInputType.number,
      cursorColor: AppColors.primary,
      style: const TextStyle(color: AppColors.authHeading, fontSize: 13),
      decoration: _decoration(
        'Installment $installmentNumber due after (days)',
      ),
      validator: (value) {
        final days = int.tryParse(value ?? '');

        if (days == null || days < 0) {
          return 'Enter 0 or more days';
        }

        return null;
      },
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged, {
    bool enabled = true,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: _decoration(label),
      items: options.map((option) {
        return DropdownMenuItem(
          value: option,
          child: Text(
            option,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        );
      }).toList(),
      onChanged: enabled ? onChanged : null,
    );
  }

  Future<DateTime?> _pickDate(DateTime? initial) async {
    return showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  Widget _dateField(
    String label,
    DateTime? date,
    ValueChanged<DateTime?> onSelected, {
    bool enabled = true,
  }) {
    return OutlinedButton.icon(
      onPressed: enabled
          ? () async {
              final selected = await _pickDate(date);
              if (selected != null && mounted) {
                setState(() => onSelected(selected));
              }
            }
          : null,
      icon: const Icon(Icons.calendar_today_outlined, size: 17),
      label: Text(
        date == null ? label : '$label: ${date.day}/${date.month}/${date.year}',
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.authHeading,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.all(15),
      ),
    );
  }

  void _syncInstallmentFields(int count) {
    while (_installmentAmountControllers.length < count) {
      _installmentAmountControllers.add(TextEditingController());
      _installmentDueAfterDaysControllers.add(TextEditingController());
    }

    while (_installmentAmountControllers.length > count) {
      _installmentAmountControllers.removeLast().dispose();
      _installmentDueAfterDaysControllers.removeLast().dispose();
    }
  }

  Widget _typeFields(bool canModify) {
    switch (_type) {
      case 'one_time':
        return Column(
          children: [
            _field(
              'Class fee (Rs.)',
              _amount,
              requiredField: true,
              numeric: true,
              readOnly: !canModify,
            ),
            const SizedBox(height: 12),
            _dateField(
              'Due date (optional)',
              _dueDate,
              (date) => _dueDate = date,
              enabled: canModify,
            ),
          ],
        );

      case 'time_based':
        return Column(
          children: [
            _field(
              'Fee per period (Rs.)',
              _amount,
              requiredField: true,
              numeric: true,
              readOnly: !canModify,
            ),
            const SizedBox(height: 12),
            _dropdown(
              'Period',
              _period,
              ['Daily', 'Weekly', 'Monthly', 'Quarterly', 'Yearly', 'Custom'],
              (value) => setState(() => _period = value!),
              enabled: canModify,
            ),
            if (_period == 'Custom') ...[
              const SizedBox(height: 12),
              _field(
                'Custom period',
                _customPeriod,
                requiredField: true,
                readOnly: !canModify,
              ),
            ],
            const SizedBox(height: 12),
            _dropdown('Payment due', _paymentDue, [
              'Before class',
              'First week of the month',
              'Specific day of the month',
              'Specific date',
            ], (value) => setState(() => _paymentDue = value!)),
            if (_paymentDue == 'Specific date') ...[
              const SizedBox(height: 12),
              _dateField(
                'Select due date',
                _dueDate,
                (date) => _dueDate = date,
              ),
            ],
            if (_paymentDue == 'Specific day of the month') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _dueDayOfMonth,
                keyboardType: TextInputType.number,
                decoration: _decoration('Due day of the month (1–31)'),
                validator: (value) {
                  final day = int.tryParse(value ?? '');

                  if (day == null || day < 1 || day > 31) {
                    return 'Enter a day between 1 and 31';
                  }

                  return null;
                },
                readOnly: !canModify,
              ),
            ],
          ],
        );

      case 'attendance_based':
        return Column(
          children: [
            _field(
              'Number of sessions',
              _sessions,
              requiredField: true,
              numeric: true,
              integerOnly: true,
              readOnly: !canModify,
            ),
            const SizedBox(height: 12),
            _field(
              'Fee (Rs.)',
              _amount,
              requiredField: true,
              numeric: true,
              readOnly: !canModify,
            ),
            const SizedBox(height: 12),
            _field(
              'Credit expiry (days)',
              _creditExpiryDays,
              requiredField: true,
              numeric: true,
              integerOnly: true,
              readOnly: !canModify,
            ),
          ],
        );

      case 'installments':
        final count = int.tryParse(_installments.text) ?? 0;
        final safeCount = count.clamp(0, 36);
        _syncInstallmentFields(safeCount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field(
              'Total course fee (Rs.)',
              _amount,
              requiredField: true,
              numeric: true,
              readOnly: !canModify,
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Equal installments',
                style: TextStyle(fontSize: 13),
              ),
              value: _equalInstallments,
              activeThumbColor: AppColors.primary,
              onChanged: canModify
                  ? (value) => setState(() => _equalInstallments = value)
                  : null,
            ),
            TextFormField(
              controller: _installments,
              keyboardType: TextInputType.number,
              decoration: _decoration('Number of installments'),
              onChanged: (_) => setState(() {}),
              readOnly: !canModify,
              validator: (value) {
                final number = int.tryParse(value ?? '');
                if (number == null || number < 1 || number > 36) {
                  return 'Enter 1–36 installments';
                }
                return null;
              },
            ),
            if (_equalInstallments && count > 0) ...[
              const SizedBox(height: 10),
              Text(
                'Each installment: Rs. '
                '${((double.tryParse(_amount.text) ?? 0) / count).toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
              ),
            ],
            for (var i = 0; i < safeCount; i++) ...[
              const SizedBox(height: 12),

              if (!_equalInstallments)
                _field(
                  'Installment ${i + 1} amount (Rs.)',
                  _installmentAmountControllers[i],
                  requiredField: true,
                  numeric: true,
                  readOnly: !canModify,
                ),

              if (!_equalInstallments) const SizedBox(height: 6),

              _daysAfterEnrollmentField(
                i + 1,
                _installmentDueAfterDaysControllers[i],
                readOnly: !canModify,
              ),
            ],
          ],
        );

      case 'other':
        return Column(
          children: [
            _field(
              'Payment amount (Rs.)',
              _amount,
              requiredField: true,
              numeric: true,
              readOnly: !canModify,
            ),
            const SizedBox(height: 12),
            _field(
              'Reason',
              _reason,
              requiredField: true,
              readOnly: !canModify,
            ),
            const SizedBox(height: 12),
            _dateField(
              'Due date (optional)',
              _dueDate,
              (date) => _dueDate = date,
            ),
          ],
        );

      case 'free_card':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'No payment is collected for this plan.',
              style: TextStyle(fontSize: 12, color: AppColors.authIcon),
            ),
            const SizedBox(height: 12),
            _field('Reason / eligibility', _reason, readOnly: !canModify),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _addDiscount() async {
    final name = TextEditingController();
    final value = TextEditingController();
    String type = 'percentage';

    final result = await showDialog<AcademicPaymentDiscountModel>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, updateDialog) => AlertDialog(
          title: const Text('Add discount'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Discount name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  items: const [
                    DropdownMenuItem(
                      value: 'percentage',
                      child: Text('Percentage'),
                    ),
                    DropdownMenuItem(
                      value: 'fixed',
                      child: Text('Fixed amount'),
                    ),
                  ],
                  onChanged: (v) => updateDialog(() => type = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: value,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: type == 'percentage'
                        ? 'Percentage (%)'
                        : 'Amount (Rs.)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final amount = double.tryParse(value.text);
                if (name.text.trim().isEmpty ||
                    amount == null ||
                    amount <= 0 ||
                    (type == 'percentage' && amount > 100)) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  AcademicPaymentDiscountModel(
                    name: name.text.trim(),
                    discountType: type == 'percentage'
                        ? 'Percentage'
                        : 'FixedAmount',
                    value: amount,
                    isPercentage: type == 'percentage',
                  ),
                );
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );

    name.dispose();
    value.dispose();

    if (result != null && mounted) {
      setState(() => _discounts.add(result));
    }
  }

  Widget _discountSection(bool canModify) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Discounts',
              style: TextStyle(fontSize: 13, color: AppColors.authHeading),
            ),
            if (canModify)
              TextButton.icon(
                onPressed: _addDiscount,
                icon: const Icon(Icons.add, size: 17),
                label: const Text('Add discount'),
              ),
          ],
        ),
        for (var i = 0; i < _discounts.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.local_offer_outlined,
              color: AppColors.primary,
            ),
            title: Text(
              _discounts[i].name,
              style: const TextStyle(fontSize: 12),
            ),
            subtitle: Text(
              _discounts[i].isPercentage
                  ? 'Percentage · ${_discounts[i].value}%'
                  : 'Fixed amount · Rs. ${_discounts[i].value}',
              style: const TextStyle(fontSize: 11),
            ),
            trailing: canModify
                ? IconButton(
                    icon: const Icon(Icons.close, color: AppColors.primary),
                    onPressed: () => setState(() => _discounts.removeAt(i)),
                  )
                : null,
          ),
      ],
    );
  }

  Widget _contributionSection(bool canModify) {
    final teacher = double.tryParse(_teacherShare.text) ?? 0;
    final institute = 100 - teacher;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contribution rules',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Enter the teacher percentage. The institute percentage '
          'will be calculated automatically.',
          style: TextStyle(fontSize: 11, color: AppColors.authIcon),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _teacherShare,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _decoration('Teacher %'),
                validator: _percentageValidator,
                onChanged: (_) => setState(() {}),
                readOnly: !canModify,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InputDecorator(
                decoration: _decoration('Institute %'),
                child: Text(
                  '${institute.toStringAsFixed(institute == institute.roundToDouble() ? 0 : 2)}%',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.authHeading,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Teacher and institute percentages always total 100%.',
          style: TextStyle(fontSize: 11, color: AppColors.authIcon),
        ),
      ],
    );
  }

  String? _percentageValidator(String? value) {
    final number = double.tryParse(value ?? '');
    if (number == null || number < 0 || number > 100) {
      return 'Enter 0–100';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_canModify()) {
      return;
    }
    if (_isSaving || !_formKey.currentState!.validate()) return;

    // currently does not support Other payments.
    if (_type == 'other') {
      await AppMessageDialog.show(
        context,
        title: 'Information',
        message: 'Other payment plans are not currently supported.',
        type: AppMessageType.info,
      );
      return;
    }

    final teacher = double.tryParse(_teacherShare.text) ?? 0;

    if (teacher < 0 || teacher > 100) {
      await AppMessageDialog.show(
        context,
        title: 'Invalid Value',
        message: 'Teacher percentage must be between 0 and 100.',
        type: AppMessageType.error,
      );
      return;
    }
    if (_type == 'time_based' &&
        _paymentDue == 'Specific date' &&
        _dueDate == null) {
      await AppMessageDialog.show(
        context,
        title: 'Missing Information',
        message: 'Please select a payment due date.',
        type: AppMessageType.error,
      );
      return;
    }

    if (_type == 'time_based' && _period == 'Custom') {
      final days = int.tryParse(_customPeriod.text.trim());

      if (days == null || days <= 0) {
        await AppMessageDialog.show(
          context,
          title: 'Invalid Value',
          message: 'Please enter a valid custom period in days.',
          type: AppMessageType.error,
        );
        return;
      }
    }

    final amount = _type == 'free_card'
        ? 0.0
        : double.parse(_amount.text.trim());

    final count = _type == 'installments'
        ? int.parse(_installments.text.trim())
        : null;

    List<Map<String, dynamic>> installmentRequest = [];

    if (_type == 'installments') {
      List<double> installmentAmounts = [];

      if (_equalInstallments) {
        final cents = (amount * 100).round();
        final baseCents = cents ~/ count!;
        final remainder = cents - baseCents * count;

        installmentAmounts = List.generate(
          count,
          (i) => (baseCents + (i == count - 1 ? remainder : 0)) / 100,
        );
      } else {
        installmentAmounts = _installmentAmountControllers
            .map((c) => double.parse(c.text.trim()))
            .toList();

        final total = installmentAmounts.fold<double>(
          0,
          (sum, value) => sum + value,
        );

        if ((total - amount).abs() > 0.01) {
          await AppMessageDialog.show(
            context,
            title: 'Validation Error',
            message: 'Installment amounts must equal the total course fee.',
            type: AppMessageType.error,
          );
          return;
        }
      }

      installmentRequest = List.generate(count!, (i) {
        return {
          'installmentNo': i + 1,
          'amount': installmentAmounts[i],
          'dueAfterDays': int.parse(
            _installmentDueAfterDaysControllers[i].text.trim(),
          ),
        };
      });
    }

    final planType = {
      'one_time': 'OneTime',
      'time_based': 'TimeBased',
      'attendance_based': 'AttendanceBased',
      'installments': 'Installment',
      'free_card': 'FreeCard',
    }[_type]!;

    String? dueRule;

    if (_type == 'time_based') {
      dueRule = {
        'Before class': 'BeforeClass',
        'First week of the month': 'FirstWeekOfMonth',
        'Specific day of the month': 'SpecificDayOfMonth',
        'Specific date': 'SpecificDate',
      }[_paymentDue];
    }

    final requestBody = <String, dynamic>{
      'name': _name.text.trim(),
      'planType': planType,
      'fee': amount,
      'period': _type == 'time_based' ? _period : null,
      'customPeriodDays': _type == 'time_based' && _period == 'Custom'
          ? int.parse(_customPeriod.text.trim())
          : null,
      'dueRule': dueRule,
      'dueDayOfMonth':
          _type == 'time_based' && _paymentDue == 'Specific day of the month'
          ? int.parse(_dueDayOfMonth.text.trim())
          : null,
      'dueDate': _type == 'time_based' && _paymentDue == 'Specific date'
          ? _dueDate?.toIso8601String()
          : _type == 'one_time'
          ? _dueDate?.toIso8601String()
          : null,
      'numberOfSessions': _type == 'attendance_based'
          ? int.parse(_sessions.text.trim())
          : null,
      'creditExpiryDays': _type == 'attendance_based'
          ? int.parse(_creditExpiryDays.text.trim())
          : null,
      'numberOfInstallments': count,
      'freeCardEligibility': _type == 'free_card' ? _reason.text.trim() : null,
      'description': _description.text.trim(),
      'teacherSharePercent': teacher,
      'installments': installmentRequest,
      'discounts': _discounts.map((discount) {
        return {
          'id': discount.id,
          'name': discount.name,
          'discountType': discount.discountType,
          'value': discount.value,
          'isPercentage': discount.isPercentage,
        };
      }).toList(),
    };

    setState(() => _isSaving = true);

    try {
      if (_isNew) {
        await _service.createAcademicPaymentPlan(requestBody);
      } else {
        requestBody['id'] = _apiOriginal!.id;
        await _service.updateAcademicPaymentPlan(requestBody);
      }

      if (!mounted) return;

      await context.read<PaymentPlanProvider>().loadPlans(widget.instituteId);

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Payment plan saved successfully.',
        type: AppMessageType.success,
        onPressed: () {
          Navigator.pop(context, true);
        },
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Save Failed',
        message: 'Unable to save:\n$error',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _delete() async {
    if (!context.read<SelectedInstituteProvider>().canDeleteModule(
      'Academic',
    )) {
      return;
    }

    if (_apiOriginal == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete payment plan?'),
        content: const Text(
          'Plans already assigned to classes cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<PaymentPlanProvider>().deletePlan(
        widget.instituteId,
        _apiOriginal!.id,
      );

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Payment plan deleted successfully.',
        type: AppMessageType.success,
        onPressed: () {
          Navigator.pop(context, true);
        },
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Delete Failed',
        message: error.toString(),
        type: AppMessageType.error,
      );
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _amount,
      _description,
      _reason,
      _sessions,
      _creditExpiryDays,
      _installments,
      _customPeriod,
      _teacherShare,
      _dueDayOfMonth,
      ..._installmentAmountControllers,
      ..._installmentDueAfterDaysControllers,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canAccessScreen = _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canViewModule('Academic');

    final canModify = _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canEditModule('Academic');

    final canDelete = permissions.canDeleteModule('Academic');
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: Text(
          _isNew ? 'New payment plan' : (_apiOriginal?.name ?? 'Payment plan'),
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!_isNew && _apiOriginal != null && canDelete)
            IconButton(
              tooltip: 'Delete payment plan',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: !canAccessScreen
          ? const Center(
              child: Text(
                'You do not have permission to access this payment plan.',
              ),
            )
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : (!_isNew && _apiOriginal == null)
          ? const Center(child: Text('Payment plan not found'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 35),
                children: [
                  _field(
                    'Plan name',
                    _name,
                    requiredField: true,
                    readOnly: !canModify,
                  ),
                  const SizedBox(height: 12),

                  _dropdown(
                    'Plan type',
                    _type,
                    _types.keys.toList(),
                    (value) => setState(() => _type = value!),
                    enabled: canModify && !_typeLocked,
                  ),

                  if (_typeLocked)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 0, 12),
                      child: Text(
                        'In use by ${_apiOriginal!.classCount} classes '
                        '— the type cannot change',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.authIcon,
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),
                  _typeFields(canModify),
                  const SizedBox(height: 15),

                  _field(
                    'Description (optional)',
                    _description,
                    lines: 2,
                    readOnly: !canModify,
                  ),

                  const SizedBox(height: 18),
                  _discountSection(canModify),

                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 14),
                  _contributionSection(canModify),

                  const SizedBox(height: 26),
                  if (canModify)
                    PrimaryButton(
                      text: 'Save payment plan',
                      isLoading: _isSaving,
                      onPressed: _save,
                    ),
                ],
              ),
            ),
    );
  }
}
