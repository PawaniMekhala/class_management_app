import 'package:flutter/foundation.dart';

import '../core/services/payment_service.dart';
import '../models/payment_model.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _service = PaymentService();

  PaymentStudentAccount? apiStudentAccount;
  bool isApiAccountLoading = false;
  String? apiAccountError;
  bool isApiCollecting = false;

  List<PaymentCharge> _charges = [];
  List<StudentPayment> _payments = [];

  bool isLoading = false;
  bool isCollecting = false;
  String? errorMessage;

  List<PaymentCharge> get charges => List.unmodifiable(_charges);

  List<PaymentCharge> get unpaidCharges =>
      _charges.where((charge) => !charge.isPaid).toList();

  List<StudentPayment> get payments => List.unmodifiable(_payments);

  double get totalDue =>
      _charges.fold(0.0, (sum, charge) => sum + charge.balance);

  double get overdue => _charges
      .where((charge) => charge.isOverdue)
      .fold(0.0, (sum, charge) => sum + charge.balance);

  Future<void> loadStudentCharges(int instituteId, int studentId) async {
    isLoading = true;
    errorMessage = null;
    _charges = [];
    notifyListeners();

    try {
      _charges = await _service.getStudentCharges(instituteId, studentId);
    } catch (error) {
      errorMessage = error.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPayments(int instituteId) async {
    _payments = await _service.getPayments(instituteId);
    notifyListeners();
  }

  Future<StudentPayment> collect({
    required int instituteId,
    required int studentId,
    required String method,
    required List<PaymentAllocation> allocations,
  }) async {
    if (isCollecting) {
      throw StateError('Payment is already being processed.');
    }

    isCollecting = true;
    errorMessage = null;
    notifyListeners();

    try {
      final payment = await _service.collectPayment(
        instituteId: instituteId,
        studentId: studentId,
        method: method,
        allocations: allocations,
      );

      _charges = await _service.getStudentCharges(instituteId, studentId);

      _payments = await _service.getPayments(instituteId);

      return payment;
    } catch (error) {
      errorMessage = error.toString();
      rethrow;
    } finally {
      isCollecting = false;
      notifyListeners();
    }
  }

  Future<void> loadApiStudentAccount(String studentId) async {
    isApiAccountLoading = true;
    apiAccountError = null;
    apiStudentAccount = null;
    notifyListeners();

    try {
      apiStudentAccount = await _service.getStudentAccount(studentId);
    } catch (error) {
      apiAccountError = error.toString();
      debugPrint('Load API student account error: $error');
    } finally {
      isApiAccountLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> collectApiPayment({
    required String studentId,
    required String method,
    String? reference,
    String? remarks,
    required List<Map<String, dynamic>> lines,
    List<Map<String, dynamic>> advance = const [],
  }) async {
    if (isApiCollecting) {
      throw StateError('Payment is already being processed.');
    }

    isApiCollecting = true;
    apiAccountError = null;
    notifyListeners();

    try {
      final receipt = await _service.collectApiPayment(
        studentId: studentId,
        method: method,
        reference: reference,
        remarks: remarks,
        lines: lines,
        advance: advance,
      );

      // Refresh the student's account after successful collection.
      await loadApiStudentAccount(studentId);

      return receipt;
    } catch (error) {
      apiAccountError = error.toString();
      debugPrint('[Payment Provider] API collection error: $error');
      rethrow;
    } finally {
      isApiCollecting = false;
      notifyListeners();
    }
  }
}
