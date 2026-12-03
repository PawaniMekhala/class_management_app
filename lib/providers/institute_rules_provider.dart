import 'package:flutter/material.dart';

import '../core/services/institute_settings_service.dart';
import '../models/institute_rules_model.dart';

class InstituteRulesProvider extends ChangeNotifier {
  final InstituteSettingsService _service = InstituteSettingsService();

  InstituteRulesModel? _rules;
  InstituteRulesModel? get rules => _rules;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadRules() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _service.getSettings();
      _rules = InstituteRulesModel.fromJson(data);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateRules(InstituteRulesModel updated) async {
    if (_isSaving) return false;

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.updateSettings(
        registrationFee: updated.registrationFee,
        lateGraceMinutes: updated.lateGraceMinutes,
        checkInWindowMinutes: updated.checkInWindowMinutes,
        maxUnpaidEntries: updated.maxUnpaidEntries,
        paymentReminderDaysBefore: updated.paymentReminderDaysBefore,
        notifyParentOnCheckIn: updated.notifyParentOnCheckIn,
        requireConsentToLinkStudent: updated.requireConsentToLinkStudent,
        expenseApprovalLimit: updated.expenseApprovalLimit,
        advanceApprovalLimit: updated.advanceApprovalLimit,
      );

      await loadRules();
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
