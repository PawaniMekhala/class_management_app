import '../../models/teacher_model.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import 'token_storage_service.dart';

class TeacherService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<TeacherModel>> getTeachers(
    int instituteId, {
    String? search,
  }) async {
    try {
      final token = await _tokenStorage.getAccessToken();

      if (token == null || token.isEmpty) {
        throw Exception(
          'Institute session missing. Please select an institute again.',
        );
      }

      final query = search?.trim() ?? '';

      final uri = Uri.parse(ApiConfig.teacherGetAll)
          .replace(queryParameters: query.isEmpty ? null : {'search': query});

      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== TEACHERS GET ALL API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');
      // debugPrint('HTTP Status: ${response.body}');
      //  debugPrint('Teachers API loaded successfully');
      // debugPrint('Number of teachers: ${teachers.length}');

      final decoded = jsonDecode(response.body);

      if (decoded['isSuccess'] != true) {
        throw Exception(decoded['message']);
      }

      final list = decoded['data']['data'] as List;

      return list.asMap().entries.map((entry) {
        return TeacherModel.fromApiJson(
          Map<String, dynamic>.from(entry.value),
          localId: entry.key + 1,
          localInstituteId: instituteId,
        );
      }).toList();

      //   return teachers;
    } on SocketException {
      throw Exception('Unable to connect to server.');
    } on TimeoutException {
      throw Exception('Request timeout.');
    } on FormatException {
      throw Exception('Invalid server response.');
    }
  }
}
