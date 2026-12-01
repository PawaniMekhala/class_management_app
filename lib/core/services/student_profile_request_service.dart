// import '../../models/student_profile_request_model.dart';

// class StudentProfileRequestService {
//   // Demo data stays in memory while this service exists.
//   final List<StudentProfileRequestModel> _demoRequests = [
//     StudentProfileRequestModel(
//       id: 1,
//       studentId: 6,
//       instituteId: 1,
//       studentName: 'Kavindu Perera',
//       studentCode: 'SIPGAM-ST0002',
//       requestedAt: DateTime(2026, 10, 3, 12),
//       changes: const [
//         ProfileFieldChange(
//           fieldName: 'Address',
//           oldValue: 'No. 12, Temple Road, Gampaha',
//           newValue: 'No. 88, Kandy Road, Gampaha',
//         ),
//         ProfileFieldChange(
//           fieldName: 'Mobile',
//           oldValue: '0763000002',
//           newValue: '0763000099',
//         ),
//       ],
//     ),
//   ];

//   Future<List<StudentProfileRequestModel>> getRequests(int instituteId) async {
//     await Future.delayed(const Duration(milliseconds: 300));

//     return _demoRequests
//         .where((request) => request.instituteId == instituteId)
//         .toList();
//   }

//   Future<void> reviewRequest({
//     required int instituteId,
//     required int requestId,
//     required bool approve,
//   }) async {
//     await Future.delayed(const Duration(milliseconds: 350));

//     final request = _demoRequests.firstWhere(
//       (item) =>
//           item.id == requestId &&
//           item.instituteId == instituteId &&
//           item.status == ProfileRequestStatus.pending,
//     );

//     request.status = approve
//         ? ProfileRequestStatus.approved
//         : ProfileRequestStatus.rejected;

//     request.reviewedAt = DateTime.now();
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/student_profile_request_model.dart';
import 'token_storage_service.dart';
import '../config/api_config.dart';

class StudentProfileRequestService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<String> _getToken() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception(
        'Institute session missing. Please select an institute again.',
      );
    }

    return token;
  }

  Future<List<StudentProfileRequestModel>> getRequests(
    int instituteId, {
    String? status,
  }) async {
    try {
      final token = await _getToken();

      final uri = Uri.parse(ApiConfig.studentProfileChanges)
          .replace(queryParameters: status == null ? null : {'status': status});

      debugPrint('========== PROFILE REQUEST API ==========');
      debugPrint('GET URL: $uri');
      debugPrint('Institute ID: $instituteId');
      debugPrint('Status filter: ${status ?? "All"}');
      debugPrint('Token available: ${token.isNotEmpty}');
      debugPrint('Sending GET request...');

      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('GET HTTP STATUS: ${response.statusCode}');
      debugPrint('GET RESPONSE BODY: ${response.body}');

      debugPrint('========== STUDENT PROFILE CHANGES ==========');
      debugPrint('HTTP Status: ${response.statusCode}');
      debugPrint('Response: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid profile requests response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] == false) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load profile requests.',
        );
      }

      dynamic data = decoded['data'] ?? decoded;

      if (data is Map<String, dynamic>) {
        data = data['data'] ?? data['items'] ?? data['requests'];
      }

      if (data is! List) {
        throw Exception('Invalid profile requests list.');
      }

      return data.map((item) {
        return StudentProfileRequestModel.fromJson(
          Map<String, dynamic>.from(item as Map),
          instituteId: instituteId,
        );
      }).toList();
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Profile requests timed out.');
    } on FormatException {
      throw Exception('Invalid JSON response from the server.');
    }
  }

  Future<void> reviewRequest({
    required String requestId,
    required bool approve,
    required String comment,
  }) async {
    try {
      final token = await _getToken();

      debugPrint('========== REVIEW PROFILE REQUEST API ==========');
      debugPrint('POST URL: ${ApiConfig.studentReviewProfileChange}');
      debugPrint('Request ID: $requestId');
      debugPrint('Approve: $approve');
      debugPrint('Comment: $comment');
      debugPrint('Sending POST request...');

      final response = await http
          .post(
            Uri.parse(ApiConfig.studentReviewProfileChange),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'id': requestId,
              'approve': approve,
              'comment': comment,
            }),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('POST HTTP STATUS: ${response.statusCode}');
      debugPrint('POST RESPONSE BODY: ${response.body}');

      debugPrint('========== REVIEW PROFILE CHANGE ==========');
      debugPrint('HTTP Status: ${response.statusCode}');
      debugPrint('Response: ${response.body}');

      final decoded = jsonDecode(response.body);

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          (decoded is Map && decoded['isSuccess'] == false)) {
        throw Exception(
          decoded is Map
              ? decoded['message']?.toString() ?? 'Unable to review request.'
              : 'Unable to review request.',
        );
      }
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Profile review request timed out.');
    } on FormatException {
      throw Exception('Invalid JSON response from the server.');
    }
  }
}
