import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';

class StudentUpdateService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<void> updateStudent({
    required Map<String, dynamic> studentData,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('No institute access token found.');
    }

    final studentId = studentData['studentId']?.toString();

    if (studentId == null || studentId.trim().isEmpty) {
      throw Exception('Student ID is required.');
    }

    final uri = Uri.parse(ApiConfig.studentUpdate);

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(studentData),
          )
          .timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 || decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Failed to update student.',
        );
      }
    } on TimeoutException {
      throw Exception(
        'Student update timed out. Check whether the changes were saved before retrying.',
      );
    } on FormatException {
      throw Exception('Invalid response received from the server.');
    }
  }
}
