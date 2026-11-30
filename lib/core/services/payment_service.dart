import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../../models/payment_model.dart';
import 'token_storage_service.dart';

class PaymentService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<Map<String, String>> _getApiHeaders() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeApiResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid Payment API response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['isSuccess'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Payment API request failed.',
      );
    }

    return decoded;
  }

  Map<String, dynamic> _getApiData(Map<String, dynamic> body) {
    final data = body['data'];

    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return data['data'] as Map<String, dynamic>;
    }

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid Payment API data.');
  }

  // Search students by name, student number, student code, ID or QR code.
  Future<List<PaymentStudent>> findStudent(String query) async {
    final searchQuery = query.trim();

    if (searchQuery.isEmpty) {
      debugPrint('[Payment Search] Empty search query.');
      return [];
    }

    if (searchQuery.length < 2) {
      debugPrint(
        '[Payment Search] Search requires at least 2 characters. '
        'Current length: ${searchQuery.length}',
      );
      return [];
    }

    try {
      final uri = Uri.parse(ApiConfig.paymentFindStudent)
          .replace(queryParameters: {'query': searchQuery});

      debugPrint('[Payment Search] Sending student search request.');

      final response = await http.get(uri, headers: await _getApiHeaders());

      debugPrint('[Payment Search] HTTP status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        debugPrint('[Payment Search] ERROR: Response is not a JSON object.');
        throw Exception('Invalid Payment API response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        final message =
            decoded['message']?.toString() ?? 'Student search failed.';

        debugPrint('[Payment Search] API ERROR: $message');

        throw Exception(message);
      }

      final data = decoded['data'];

      if (data is! Map<String, dynamic>) {
        debugPrint('[Payment Search] ERROR: Invalid data object.');
        throw Exception('Invalid student search data.');
      }

      final studentList = data['data'];

      if (studentList is! List) {
        debugPrint('[Payment Search] ERROR: Student results are not a list.');
        throw Exception('Invalid student search results.');
      }

      final students = studentList
          .map(
            (item) =>
                PaymentStudent.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();

      debugPrint(
        '[Payment Search] SUCCESS: ${students.length} student(s) found.',
      );

      return students;
    } catch (e, stackTrace) {
      debugPrint('[Payment Search] ERROR: $e');
      debugPrint('[Payment Search] Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Load a student's payment account, enrollments and open fees.
  Future<PaymentStudentAccount> getStudentAccount(String studentId) async {
    try {
      final uri = Uri.parse(ApiConfig.paymentStudentAccount)
          .replace(queryParameters: {'studentId': studentId});

      final response = await http.get(uri, headers: await _getApiHeaders());

      final body = _decodeApiResponse(response);
      final data = _getApiData(body);

      return PaymentStudentAccount.fromJson(data);
    } catch (e) {
      debugPrint('Get student payment account error: $e');
      rethrow;
    }
  }

  Future<List<PaymentReceipt>> getAllReceipts({
    required DateTime from,
    required DateTime to,
  }) async {
    try {
      String formatDate(DateTime date) {
        final year = date.year.toString().padLeft(4, '0');
        final month = date.month.toString().padLeft(2, '0');
        final day = date.day.toString().padLeft(2, '0');
        return '$year-$month-$day';
      }

      final uri = Uri.parse(ApiConfig.paymentGetAll).replace(
        queryParameters: {'from': formatDate(from), 'to': formatDate(to)},
      );

      debugPrint('[Payment Receipts] Loading receipts...');

      final response = await http.get(uri, headers: await _getApiHeaders());

      debugPrint('[Payment Receipts] HTTP status: ${response.statusCode}');

      final body = _decodeApiResponse(response);
      final outerData = body['data'];

      if (outerData is! Map<String, dynamic>) {
        throw Exception('Invalid receipts response from server.');
      }

      final receiptList = outerData['data'];

      if (receiptList is! List) {
        throw Exception('Receipt list was not returned by the server.');
      }

      final receipts = receiptList
          .map(
            (item) =>
                PaymentReceipt.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();

      debugPrint('[Payment Receipts] Loaded ${receipts.length} receipt(s).');

      return receipts;
    } catch (e, stackTrace) {
      debugPrint('[Payment Receipts] ERROR: $e');
      debugPrint('[Payment Receipts] Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<PaymentReceipt> getReceiptById(String id) async {
    try {
      final uri = Uri.parse(ApiConfig.paymentGetById)
          .replace(queryParameters: {'id': id});

      debugPrint('[Payment Receipt Details] Loading receipt: $id');

      final response = await http.get(uri, headers: await _getApiHeaders());

      debugPrint(
        '[Payment Receipt Details] HTTP status: ${response.statusCode}',
      );

      final body = _decodeApiResponse(response);
      final data = _getApiData(body);

      return PaymentReceipt.fromJson(data);
    } catch (e, stackTrace) {
      debugPrint('[Payment Receipt Details] ERROR: $e');
      debugPrint('[Payment Receipt Details] Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Load outstanding fees from the backend API.
  Future<List<PaymentOutstandingItem>> getApiOutstanding({
    bool overdueOnly = false,
    String? search,
    String? classId,
  }) async {
    try {
      final queryParameters = <String, String>{
        'overdueOnly': overdueOnly.toString(),
      };

      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }

      if (classId != null && classId.trim().isNotEmpty) {
        queryParameters['classId'] = classId.trim();
      }

      final uri = Uri.parse(ApiConfig.paymentOutstanding)
          .replace(queryParameters: queryParameters);

      debugPrint('[Payment Outstanding] Loading outstanding fees...');

      final response = await http.get(uri, headers: await _getApiHeaders());

      debugPrint('[Payment Outstanding] HTTP status: ${response.statusCode}');

      final body = _decodeApiResponse(response);
      final outerData = body['data'];

      if (outerData is! Map<String, dynamic>) {
        throw Exception('Invalid outstanding response from server.');
      }

      final outstandingList = outerData['data'];

      if (outstandingList is! List) {
        throw Exception('Outstanding fee list was not returned.');
      }

      final results = outstandingList.map((item) {
        return PaymentOutstandingItem.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();

      debugPrint('[Payment Outstanding] Loaded ${results.length} record(s).');

      return results;
    } catch (e, stackTrace) {
      debugPrint('[Payment Outstanding] ERROR: $e');
      debugPrint('[Payment Outstanding] Stack trace: $stackTrace');
      rethrow;
    }
  }

  // Collect a payment through the backend API.
  Future<Map<String, dynamic>> collectApiPayment({
    required String studentId,
    required String method,
    String? reference,
    String? remarks,
    required List<Map<String, dynamic>> lines,
    List<Map<String, dynamic>> advance = const [],
  }) async {
    try {
      if (lines.isEmpty) {
        throw Exception('Select at least one fee.');
      }

      const allowedMethods = {
        'Cash',
        'Card',
        'BankTransfer',
        'Online',
        'Cheque',
        'Other',
      };

      if (!allowedMethods.contains(method)) {
        throw Exception('Invalid payment method.');
      }

      if (method != 'Cash' && (reference == null || reference.trim().isEmpty)) {
        throw Exception(
          'A reference number is required for this payment method.',
        );
      }

      for (final line in lines) {
        final feeId = line['studentFeeId']?.toString();
        final amount = line['amount'];

        if (feeId == null || feeId.isEmpty) {
          throw Exception('Invalid student fee ID.');
        }

        if (amount is! num || !amount.isFinite || amount <= 0) {
          throw Exception('Enter a valid payment amount for each fee.');
        }
      }

      final uri = Uri.parse(ApiConfig.paymentCollect);

      final payload = {
        'studentId': studentId,
        'method': method,
        'reference': reference?.trim().isEmpty == true
            ? null
            : reference?.trim(),
        'remarks': remarks?.trim().isEmpty == true ? null : remarks?.trim(),
        'lines': lines,
        'advance': advance,
      };

      debugPrint('[Payment Collect] Sending payment request.');

      final response = await http.post(
        uri,
        headers: await _getApiHeaders(),
        body: jsonEncode(payload),
      );

      debugPrint('[Payment Collect] HTTP status: ${response.statusCode}');

      final body = _decodeApiResponse(response);
      final receiptData = _getApiData(body);

      debugPrint('[Payment Collect] Payment collected successfully.');

      return receiptData;
    } catch (e, stackTrace) {
      debugPrint('[Payment Collect] ERROR: $e');
      debugPrint('[Payment Collect] Stack trace: $stackTrace');
      rethrow;
    }
  }

  Future<void> waiveApiFee({
    required String studentFeeId,
    required String reason,
  }) async {
    if (studentFeeId.trim().isEmpty) {
      throw ArgumentError('Student fee ID is required.');
    }

    if (reason.trim().isEmpty) {
      throw ArgumentError('A reason is required to waive a fee.');
    }

    try {
      final uri = Uri.parse(ApiConfig.paymentWaiveFee);

      debugPrint('[Payment Waive Fee] Submitting fee waiver...');

      final response = await http.post(
        uri,
        headers: await _getApiHeaders(),
        body: jsonEncode({
          'studentFeeId': studentFeeId,
          'reason': reason.trim(),
        }),
      );

      debugPrint('[Payment Waive Fee] HTTP status: ${response.statusCode}');

      _decodeApiResponse(response);

      debugPrint('[Payment Waive Fee] Fee waived successfully.');
    } catch (e, stackTrace) {
      debugPrint('[Payment Waive Fee] ERROR: $e');
      debugPrint('[Payment Waive Fee] Stack trace: $stackTrace');
      rethrow;
    }
  }

  static final List<PaymentCharge> _charges = [];
  static final List<StudentPayment> _payments = [];
  static bool _demoChargesInitialized = false;

  Future<List<PaymentCharge>> getStudentCharges(
    int instituteId,
    int studentId,
  ) async {
    _initializeDemoCharges();
    return _charges
        .where(
          (charge) =>
              charge.instituteId == instituteId &&
              charge.studentId == studentId,
        )
        .toList();
  }

  Future<List<PaymentCharge>> getOutstandingCharges(int instituteId) async {
    _initializeDemoCharges();

    await Future.delayed(const Duration(milliseconds: 300));

    return _charges
        .where(
          (charge) => charge.instituteId == instituteId && charge.balance > 0,
        )
        .toList();
  }

  // GET /api/institutes/{instituteId}/payments
  Future<List<StudentPayment>> getPayments(int instituteId) async {
    return _payments
        .where((payment) => payment.instituteId == instituteId)
        .toList();
  }

  // Temporary demo helper.
  Future<void> addDemoCharge(PaymentCharge charge) async {
    _initializeDemoCharges();

    if (_charges.any(
      (item) => item.id == charge.id && item.instituteId == charge.instituteId,
    )) {
      throw Exception('Charge already exists.');
    }

    _charges.add(charge);
  }

  // POST /api/institutes/{instituteId}/payments
  Future<StudentPayment> collectPayment({
    required int instituteId,
    required int studentId,
    required String method,
    required List<PaymentAllocation> allocations,
  }) async {
    _initializeDemoCharges();
    const allowedMethods = {'cash', 'card', 'bank_transfer', 'online'};

    if (!allowedMethods.contains(method)) {
      throw Exception('Invalid payment method.');
    }

    if (allocations.isEmpty) {
      throw Exception('Select at least one charge.');
    }

    final chargeIds = allocations.map((a) => a.chargeId).toSet();

    if (chargeIds.length != allocations.length) {
      throw Exception('Duplicate charge selected.');
    }

    final updates = <int, PaymentCharge>{};
    double total = 0;

    // Validate every allocation before changing any data.
    for (final allocation in allocations) {
      final index = _charges.indexWhere(
        (charge) =>
            charge.id == allocation.chargeId &&
            charge.instituteId == instituteId &&
            charge.studentId == studentId,
      );

      if (index == -1) {
        throw Exception('Charge not found.');
      }

      final charge = _charges[index];

      if (!allocation.amount.isFinite ||
          allocation.amount <= 0 ||
          allocation.amount > charge.balance + 0.001) {
        throw Exception('Invalid payment amount for ${charge.className}.');
      }

      updates[index] = charge.copyWith(
        paidAmount: charge.paidAmount + allocation.amount,
      );

      total += allocation.amount;
    }

    final nextId = _payments.isEmpty ? 1 : _payments.last.id + 1;

    final payment = StudentPayment(
      id: nextId,
      instituteId: instituteId,
      studentId: studentId,
      paidAt: DateTime.now(),
      method: method,
      amount: total,
      allocations: List.unmodifiable(allocations),
      receiptNumber: 'PAY-${nextId.toString().padLeft(6, '0')}',
    );

    // Demo update: all validation has succeeded.
    for (final entry in updates.entries) {
      _charges[entry.key] = entry.value;
    }

    _payments.add(payment);

    return payment;
  }

  void _initializeDemoCharges() {
    if (_demoChargesInitialized) return;

    // _charges.addAll([
    //   PaymentCharge(
    //     id: 1,
    //     instituteId: 1,
    //     studentId: 9,
    //     enrollmentId: 0, // Demo only; replace with real enrollment ID.
    //     classId: 4,
    //     className: '2026 A/L Biology (Revision)',
    //     description: 'October 2026 · A/L monthly fee',
    //     dueDate: DateTime(2026, 10, 7),
    //     originalAmount: 3000,
    //     discountAmount: 300,
    //     paidAmount: 0,
    //     discountDescription: 'Sibling discount (10%)',
    //     tuteDescription: 'Biology — Unit 4',
    //   ),
    //   PaymentCharge(
    //     id: 2,
    //     instituteId: 1,
    //     studentId: 9,
    //     enrollmentId: 0, // Demo only.
    //     classId: 3,
    //     className: '2026 A/L Chemistry (Revision)',
    //     description: 'October 2026 · A/L monthly fee',
    //     dueDate: DateTime(2026, 10, 7),
    //     originalAmount: 3000,
    //     discountAmount: 0,
    //     paidAmount: 0,
    //     tuteDescription: 'Chemistry — Unit 04',
    //   ),
    // ]);

    _demoChargesInitialized = true;
  }
}
