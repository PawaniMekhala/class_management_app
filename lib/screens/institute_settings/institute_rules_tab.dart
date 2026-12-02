import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/institute_rules_model.dart';
import '../../providers/institute_rules_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class InstituteRulesTab extends StatefulWidget {
  const InstituteRulesTab({super.key});

  @override
  State<InstituteRulesTab> createState() => _InstituteRulesTabState();
}

class _InstituteRulesTabState extends State<InstituteRulesTab> {
  final _formKey = GlobalKey<FormState>();

  final _registrationFeeController = TextEditingController();
  final _lateGraceController = TextEditingController();
  final _checkInWindowController = TextEditingController();
  final _maxUnpaidController = TextEditingController();
  final _reminderDaysController = TextEditingController();
  final _expenseLimitController = TextEditingController();
  final _advanceLimitController = TextEditingController();

  bool _notifyParentOnCheckIn = false;
  bool _requireConsentToLinkStudent = false;

  bool _initialized = false;

  @override
  void dispose() {
    _registrationFeeController.dispose();
    _lateGraceController.dispose();
    _checkInWindowController.dispose();
    _maxUnpaidController.dispose();
    _reminderDaysController.dispose();
    _expenseLimitController.dispose();
    _advanceLimitController.dispose();
    super.dispose();
  }

  void _populateForm(InstituteRulesModel rules) {
    if (_initialized) return;

    _registrationFeeController.text = rules.registrationFee.toString();
    _lateGraceController.text = rules.lateGraceMinutes.toString();
    _checkInWindowController.text = rules.checkInWindowMinutes.toString();
    _maxUnpaidController.text = rules.maxUnpaidEntries.toString();
    _reminderDaysController.text = rules.paymentReminderDaysBefore.toString();
    _expenseLimitController.text = rules.expenseApprovalLimit.toString();
    _advanceLimitController.text = rules.advanceApprovalLimit.toString();

    _notifyParentOnCheckIn = rules.notifyParentOnCheckIn;
    _requireConsentToLinkStudent = rules.requireConsentToLinkStudent;

    _initialized = true;
  }

  String? _validateNumber(String? value, {bool decimal = false}) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }

    final number = decimal
        ? double.tryParse(value.trim())
        : int.tryParse(value.trim());

    if (number == null || number < 0) {
      return 'Enter a valid non-negative ${decimal ? 'number' : 'whole number'}';
    }

    return null;
  }

  Widget _numberField({
    required String label,
    required TextEditingController controller,
    bool decimal = false,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) => _validateNumber(value, decimal: decimal),
      ),
    );
  }

  Future<void> _saveRules() async {
    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canEditModule('Settings')) {
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<InstituteRulesProvider>();

    final updated = InstituteRulesModel(
      registrationFee: double.parse(_registrationFeeController.text.trim()),
      lateGraceMinutes: int.parse(_lateGraceController.text.trim()),
      checkInWindowMinutes: int.parse(_checkInWindowController.text.trim()),
      maxUnpaidEntries: int.parse(_maxUnpaidController.text.trim()),
      paymentReminderDaysBefore: int.parse(_reminderDaysController.text.trim()),
      notifyParentOnCheckIn: _notifyParentOnCheckIn,
      requireConsentToLinkStudent: _requireConsentToLinkStudent,
      expenseApprovalLimit: double.parse(_expenseLimitController.text.trim()),
      advanceApprovalLimit: double.parse(_advanceLimitController.text.trim()),
    );

    final success = await provider.updateRules(updated);

    if (!mounted) return;

    if (success) {
      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Institute rules updated successfully.',
        type: AppMessageType.success,
      );
    } else {
      AppMessageDialog.show(
        context,
        title: 'Update Failed',
        message: provider.errorMessage ?? 'Unable to update institute rules.',
        type: AppMessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<InstituteRulesProvider>(
      builder: (context, provider, child) {
        final rules = provider.rules;

        final permissions = context.watch<SelectedInstituteProvider>();
        final canViewRules = permissions.canViewModule('Settings');
        final canEditRules = permissions.canEditModule('Settings');

        if (!canViewRules) {
          return const Center(
            child: Text('You do not have permission to view institute rules.'),
          );
        }

        if (provider.isLoading && rules == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (rules == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    provider.errorMessage ?? 'Unable to load institute rules.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: provider.loadRules,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        _populateForm(rules);

        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Institute rules',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.authHeading,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Configure registration, attendance and approval settings.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 20),

              _numberField(
                label: 'Registration fee',
                controller: _registrationFeeController,
                decimal: true,
                readOnly: !canEditRules,
              ),
              _numberField(
                label: 'Late grace period (minutes)',
                controller: _lateGraceController,
                readOnly: !canEditRules,
              ),
              _numberField(
                label: 'Check-in window (minutes)',
                controller: _checkInWindowController,
                readOnly: !canEditRules,
              ),
              _numberField(
                label: 'Maximum unpaid entries',
                controller: _maxUnpaidController,
                readOnly: !canEditRules,
              ),
              _numberField(
                label: 'Payment reminder days before due date',
                controller: _reminderDaysController,
                readOnly: !canEditRules,
              ),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Notify parent on check-in'),
                value: _notifyParentOnCheckIn,
                onChanged: canEditRules
                    ? (value) {
                        setState(() => _notifyParentOnCheckIn = value);
                      }
                    : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Require consent to link student'),
                value: _requireConsentToLinkStudent,
                onChanged: canEditRules
                    ? (value) {
                        setState(() => _requireConsentToLinkStudent = value);
                      }
                    : null,
              ),

              const SizedBox(height: 12),

              _numberField(
                label: 'Expense approval limit',
                controller: _expenseLimitController,
                decimal: true,
                readOnly: !canEditRules,
              ),
              _numberField(
                label: 'Advance approval limit',
                controller: _advanceLimitController,
                decimal: true,
                readOnly: !canEditRules,
              ),

              const SizedBox(height: 8),

              if (canEditRules)
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: provider.isSaving ? null : _saveRules,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: provider.isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save rules'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
