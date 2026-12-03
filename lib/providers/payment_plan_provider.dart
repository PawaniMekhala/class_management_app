import 'package:flutter/foundation.dart';

import '../core/services/payment_plan_service.dart';
import '../models/academic_payment_plan_model.dart';
import '../models/payment_plan_model.dart';

class PaymentPlanProvider extends ChangeNotifier {
  final PaymentPlanService _service = PaymentPlanService();

  List<AcademicPaymentPlanModel> _plans = [];
  String _search = '';
  int? _currentInstituteId;
  int _requestId = 0;

  bool isLoading = false;
  String? errorMessage;

  // All plans, without search filtering.
  List<AcademicPaymentPlanModel> get allPlans => List.unmodifiable(_plans);

  // Filtered plans for the Academic Payment Plans screen.
  List<AcademicPaymentPlanModel> get plans {
    final query = _search.trim().toLowerCase();

    if (query.isEmpty) {
      return List.unmodifiable(_plans);
    }

    return _plans.where((plan) {
      return plan.name.toLowerCase().contains(query) ||
          plan.planType.toLowerCase().contains(query) ||
          plan.description.toLowerCase().contains(query);
    }).toList();
  }

  void searchPlans(String query) {
    _search = query;
    notifyListeners();
  }

  Future<void> loadPlans(int instituteId) async {
    final requestId = ++_requestId;
    final instituteChanged = _currentInstituteId != instituteId;

    _currentInstituteId = instituteId;

    if (instituteChanged) {
      _plans = [];
      _search = '';
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getAcademicPaymentPlans();

      if (requestId != _requestId) return;

      _plans = result;
    } catch (error) {
      if (requestId != _requestId) return;

      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (requestId == _requestId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> savePlan(PaymentPlanModel plan) async {
    await _service.savePlan(plan);
    await loadPlans(plan.instituteId);
  }

  Future<void> deletePlan(int instituteId, String planId) async {
    await _service.deleteAcademicPaymentPlan(planId);
    await loadPlans(instituteId);
  }
}
