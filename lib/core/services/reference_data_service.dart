import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';

class ReferenceDataService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<Map<String, dynamic>>> getGrades(String category) async {
    return _getList(
      ApiConfig.gradesGetAll,
      queryParameters: {'category': category},
      errorMessage: 'Unable to load grades.',
    );
  }

  Future<List<Map<String, dynamic>>> getSubjects() async {
    return _getList(
      ApiConfig.subjectsGetAll,
      errorMessage: 'Unable to load subjects.',
    );
  }

  Future<List<Map<String, dynamic>>> getTeachers() async {
    return _getList(
      ApiConfig.teacherGetAll,
      errorMessage: 'Unable to load teachers.',
    );
  }

  Future<List<Map<String, dynamic>>> getPaymentPlans() async {
    return _getList(
      ApiConfig.paymentPlansGetAll,
      errorMessage: 'Unable to load payment plans.',
    );
  }

  Future<List<Map<String, dynamic>>> _getList(
    String endpoint, {
    Map<String, String>? queryParameters,
    required String errorMessage,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final uri = Uri.parse(endpoint).replace(queryParameters: queryParameters);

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

      if (response.statusCode != 200 || decoded['isSuccess'] != true) {
        throw Exception(decoded['message']?.toString() ?? errorMessage);
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic> || wrapper['data'] is! List) {
        throw Exception('Invalid data received from server.');
      }

      return (wrapper['data'] as List)
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on TimeoutException {
      throw Exception('Request timed out.');
    } on FormatException {
      throw Exception('Invalid response from server.');
    }
  }
}
