import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../services/token_storage_service.dart';
import '../../models/student_detail_model.dart';

class StudentDetailService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<StudentDetailModel> getStudentDetails({
    required String studentId,
    required int instituteId,
    required int localId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('No institute access token found.');
    }

    final uri = Uri.parse(ApiConfig.studentGetById)
        .replace(queryParameters: {'studentId': studentId});

    try {
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      debugPrint('========== STUDENT GET BY ID ==========');
      debugPrint('HTTP Status: ${response.body}');

      if (response.statusCode != 200 || decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Failed to load student details.',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map || wrapper['data'] is! Map) {
        throw Exception('Student details were not returned.');
      }

      final studentJson = Map<String, dynamic>.from(wrapper['data'] as Map);

      return StudentDetailModel.fromApiJson(
        studentJson,
        localId: localId,
        instituteId: instituteId,
      );
    } on TimeoutException {
      throw Exception('Student details request timed out.');
    }
  }
}
