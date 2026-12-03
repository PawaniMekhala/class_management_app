import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'token_storage_service.dart';

class StudentStatusService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<String> setStudentStatus({
    required String studentId,
    required String status,
  }) async {
    const allowedStatuses = ['Active', 'Suspended', 'Inactive'];

    if (studentId.trim().isEmpty) {
      throw Exception('Student ID is missing.');
    }

    if (!allowedStatuses.contains(status)) {
      throw Exception('Invalid student status.');
    }

    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Institute access token not found.');
    }

    final uri = Uri.parse('https://mcleapi.dtl.lk/api/IMS/Student/SetStatus');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'studentId': studentId, 'status': status}),
          )
          .timeout(const Duration(seconds: 30));

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 || decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Failed to update student status.',
        );
      }

      return decoded['message']?.toString() ??
          'Student status updated successfully.';
    } on TimeoutException {
      throw Exception('Status update timed out. Please try again.');
    } on FormatException {
      throw Exception('Invalid response received from the server.');
    }
  }
}
