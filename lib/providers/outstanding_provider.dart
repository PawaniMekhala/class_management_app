import 'package:flutter/material.dart';

import '../core/services/outstanding_service.dart';
import '../models/outstanding_model.dart';
import '../models/payment_model.dart';
import '../core/services/payment_service.dart';

class OutstandingProvider extends ChangeNotifier {
  final OutstandingService _service = OutstandingService();
  final PaymentService _paymentService = PaymentService();

  List<OutstandingModel> _outstanding = [];

  bool _isLoading = false;
  String? _errorMessage;

  List<OutstandingModel> get outstanding => List.unmodifiable(_outstanding);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> loadOutstanding(int instituteId) async {
    _isLoading = true;
    _errorMessage = null;
    _outstanding = [];
    notifyListeners();

    try {
      _outstanding = await _service.getOutstanding(instituteId);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Backend API outstanding records
  List<PaymentOutstandingItem> _apiOutstanding = [];
  bool _isApiLoading = false;
  String? _apiErrorMessage;

  List<PaymentOutstandingItem> get apiOutstanding =>
      List.unmodifiable(_apiOutstanding);

  bool get isApiLoading => _isApiLoading;

  String? get apiErrorMessage => _apiErrorMessage;

  Future<void> loadApiOutstanding({
    bool overdueOnly = false,
    String? search,
    String? classId,
  }) async {
    _isApiLoading = true;
    _apiErrorMessage = null;
    _apiOutstanding = [];
    notifyListeners();

    try {
      _apiOutstanding = await _service.getApiOutstanding(
        overdueOnly: overdueOnly,
        search: search,
        classId: classId,
      );

      debugPrint(
        '[Outstanding Provider] Loaded ${_apiOutstanding.length} record(s).',
      );
    } catch (error) {
      _apiErrorMessage = error.toString();
      debugPrint('[Outstanding Provider] API error: $error');
    } finally {
      _isApiLoading = false;
      notifyListeners();
    }
  }

  Future<void> waiveApiFee({
    required String studentFeeId,
    required String reason,
  }) async {
    try {
      _apiErrorMessage = null;
      notifyListeners();

      await _paymentService.waiveApiFee(
        studentFeeId: studentFeeId,
        reason: reason,
      );

      debugPrint('[Outstanding Provider] Fee waived successfully.');

      // Refresh the outstanding records after the successful waiver.
      await loadApiOutstanding();
    } catch (error) {
      _apiErrorMessage = error.toString();
      debugPrint('[Outstanding Provider] Waive fee error: $error');
      notifyListeners();
      rethrow;
    }
  }
}
