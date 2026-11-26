// import 'package:flutter/material.dart';

// import '../core/services/refund_service.dart';
// import '../models/refund_model.dart';

// class RefundProvider extends ChangeNotifier {
//   final RefundService _service = RefundService();

//   List<RefundModel> _refunds = [];

//   bool _isLoading = false;
//   String? _errorMessage;

//   List<RefundModel> get refunds => List.unmodifiable(_refunds);

//   bool get isLoading => _isLoading;

//   String? get errorMessage => _errorMessage;

//   Future<void> loadRefunds(int instituteId) async {
//     _isLoading = true;
//     _errorMessage = null;
//     _refunds = [];
//     notifyListeners();

//     try {
//       _refunds = await _service.getRefunds(instituteId);
//     } catch (error) {
//       _errorMessage = error.toString();
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
// }

import 'package:flutter/material.dart';

import '../core/services/refund_service.dart';
import '../models/refund_model.dart';

class RefundProvider extends ChangeNotifier {
  final RefundService _service = RefundService();

  List<RefundModel> _refunds = [];

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<RefundModel> get refunds => List.unmodifiable(_refunds);
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  // Load refunds from the backend API.
  Future<void> loadRefunds() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _refunds = await _service.getRefunds();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Submit a new refund request.
  Future<void> requestRefund({
    required String paymentId,
    required String refundType,
    required double amount,
    required String reason,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.requestRefund(
        paymentId: paymentId,
        refundType: refundType,
        amount: amount,
        reason: reason,
      );

      await loadRefunds();
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // Approve or reject a refund request.
  Future<void> reviewRefund({
    required String refundId,
    required bool approve,
    String? comment,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.reviewRefund(
        refundId: refundId,
        approve: approve,
        comment: comment,
      );

      await loadRefunds();
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
