// import '../../models/refund_model.dart';

// class RefundService {
//   // TO DO BACKEND:
//   // GET /api/institutes/{instituteId}/refunds
//   //
//   // The backend must verify that the logged-in user
//   // has permission to view refunds for this institute.

//   Future<List<RefundModel>> getRefunds(int instituteId) async {
//     await Future.delayed(const Duration(milliseconds: 300));

//     final refunds = <RefundModel>[
//       RefundModel(
//         id: 1,
//         instituteId: 1,
//         studentId: 9,
//         refundNumber: 'REF-000001',
//         receiptNumber: 'PAY-000001',
//         studentName: 'Sachini Fernando',
//         studentCode: 'SIPGAM-ST0003',
//         amount: 1000,
//         reason: 'Overpayment',
//         method: 'cash',
//         status: 'completed',
//         requestedAt: DateTime(2026, 10, 10, 10, 30),
//         processedAt: DateTime(2026, 10, 10, 11, 0),
//         processedBy: 'Institute Admin',
//         notes: 'Demo refund for UI testing.',
//       ),
//       RefundModel(
//         id: 2,
//         instituteId: 1,
//         studentId: 7,
//         refundNumber: 'REF-000002',
//         receiptNumber: 'PAY-000002',
//         studentName: 'Nethmi Silva',
//         studentCode: 'SIPGAM-ST0001',
//         amount: 1500,
//         reason: 'Class cancellation',
//         method: 'bank_transfer',
//         status: 'pending',
//         requestedAt: DateTime(2026, 10, 15, 9, 15),
//         referenceNumber: null,
//         notes: 'Demo pending refund.',
//       ),
//       RefundModel(
//         id: 3,
//         instituteId: 1,
//         studentId: 6,
//         refundNumber: 'REF-000003',
//         receiptNumber: 'PAY-000003',
//         studentName: 'Kavindu Perera',
//         studentCode: 'SIPGAM-ST0002',
//         amount: 2000,
//         reason: 'Duplicate payment',
//         method: 'online',
//         status: 'approved',
//         requestedAt: DateTime(2026, 10, 18, 14, 20),
//         notes: 'Demo approved refund.',
//       ),
//     ];

//     return refunds
//         .where((refund) => refund.instituteId == instituteId)
//         .toList();
//   }
// }

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../../models/refund_model.dart';
import 'token_storage_service.dart';

class RefundService {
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
      throw Exception('Invalid Refund API response.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['isSuccess'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Refund API request failed.',
      );
    }

    return decoded;
  }

  // GET /Payment/Refunds
  Future<List<RefundModel>> getRefunds() async {
    try {
      debugPrint('[Refunds] Loading refunds...');

      final response = await http.get(
        Uri.parse(ApiConfig.paymentRefunds),
        headers: await _getApiHeaders(),
      );

      debugPrint('[Refunds] HTTP status: ${response.statusCode}');

      final body = _decodeApiResponse(response);
      final outerData = body['data'];

      if (outerData is! Map<String, dynamic>) {
        throw Exception('Invalid refunds response from server.');
      }

      final refundList = outerData['data'];

      if (refundList is! List) {
        throw Exception('Refund list was not returned by the server.');
      }

      final refunds = refundList
          .map(
            (item) =>
                RefundModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();

      debugPrint('[Refunds] Loaded ${refunds.length} refund(s).');

      return refunds;
    } catch (e, stackTrace) {
      debugPrint('[Refunds] ERROR: $e');
      debugPrint('[Refunds] Stack trace: $stackTrace');
      rethrow;
    }
  }

  // POST /Payment/RequestRefund
  Future<void> requestRefund({
    required String paymentId,
    required String refundType,
    required double amount,
    required String reason,
  }) async {
    if (paymentId.trim().isEmpty) {
      throw ArgumentError('Payment ID is required.');
    }

    if (!{'Refund', 'Adjustment'}.contains(refundType)) {
      throw ArgumentError('Invalid refund type.');
    }

    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError('Enter a valid refund amount.');
    }

    if (reason.trim().isEmpty) {
      throw ArgumentError('A reason is required.');
    }

    try {
      debugPrint('[Refund Request] Sending refund request...');

      final response = await http.post(
        Uri.parse(ApiConfig.paymentRequestRefund),
        headers: await _getApiHeaders(),
        body: jsonEncode({
          'paymentId': paymentId,
          'refundType': refundType,
          'amount': amount,
          'reason': reason.trim(),
        }),
      );

      debugPrint('[Refund Request] HTTP status: ${response.statusCode}');

      _decodeApiResponse(response);

      debugPrint('[Refund Request] Request submitted successfully.');
    } catch (e, stackTrace) {
      debugPrint('[Refund Request] ERROR: $e');
      debugPrint('[Refund Request] Stack trace: $stackTrace');
      rethrow;
    }
  }

  // POST /Payment/ReviewRefund
  Future<void> reviewRefund({
    required String refundId,
    required bool approve,
    String? comment,
  }) async {
    if (refundId.trim().isEmpty) {
      throw ArgumentError('Refund ID is required.');
    }

    try {
      debugPrint('[Refund Review] Submitting refund review...');

      final response = await http.post(
        Uri.parse(ApiConfig.paymentReviewRefund),
        headers: await _getApiHeaders(),
        body: jsonEncode({
          'refundId': refundId,
          'approve': approve,
          'comment': comment?.trim().isEmpty == true ? null : comment?.trim(),
        }),
      );

      debugPrint('[Refund Review] HTTP status: ${response.statusCode}');

      _decodeApiResponse(response);

      debugPrint('[Refund Review] Review submitted successfully.');
    } catch (e, stackTrace) {
      debugPrint('[Refund Review] ERROR: $e');
      debugPrint('[Refund Review] Stack trace: $stackTrace');
      rethrow;
    }
  }
}
