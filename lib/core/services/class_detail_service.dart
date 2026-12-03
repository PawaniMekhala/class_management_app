import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../models/class_detail_model.dart';
import '../../core/config/api_config.dart';
import 'token_storage_service.dart';

class ClassDetailService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<ClassDetailApiModel> getClassById(String classId) async {
    try {
      // Get the saved access token.
      final token = await _tokenStorage.getAccessToken();

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please log in again.');
      }

      // Call the GetById API.
      final uri = Uri.parse(ApiConfig.classGetById)
          .replace(queryParameters: {'id': classId});

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      debugPrint('========== CLASS GET BY ID ClassDetailService ==========');
      debugPrint('HTTP Status: ${response.statusCode}');
      // debugPrint(response.body);

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to load class details. HTTP ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid response received from server.');
      }

      if (decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load class details.',
        );
      }

      final responseData = decoded['data'];

      if (responseData is! Map<String, dynamic> ||
          responseData['data'] is! Map<String, dynamic>) {
        throw Exception('Class details were not found in the response.');
      }

      return ClassDetailApiModel.fromJson(
        responseData['data'] as Map<String, dynamic>,
      );
    } catch (e) {
      debugPrint('CLASS DETAIL SERVICE ERROR: $e');
      rethrow;
    }
  }
}
