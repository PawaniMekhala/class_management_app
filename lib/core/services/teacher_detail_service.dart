import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';

import '../../models/teacher_detail_model.dart';
import '../../models/teacher_model.dart';

class TeacherDetailService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<TeacherDetailModel> getTeacherDetails({
    required int instituteId,
    required TeacherModel teacher,
  }) async {
    try {
      final token = await _tokenStorage.getAccessToken();

      if (token == null || token.isEmpty) {
        throw Exception('Institute session missing.');
      }

      final uri = Uri.parse(ApiConfig.teacherGetById)
          .replace(queryParameters: {'teacherId': teacher.teacherId});
      debugPrint('teacher.id = ${teacher.id}');
      debugPrint('teacher.teacherId = ${teacher.teacherId}');

      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== GET TEACHER DETAILS API ==========');
      // debugPrint('URL: $uri');
      debugPrint('Status Code: ${response.statusCode}');
      // debugPrint('Response: ${response.body}');

      final decoded = jsonDecode(response.body);

      // if (decoded['isSuccess'] != true) {
      //   throw Exception(decoded['message']);
      // }
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load teacher details.',
        );
      }

      final json = Map<String, dynamic>.from(decoded['data']['data']);
      debugPrint('Teacher JSON:');
      debugPrint(jsonEncode(json));

      return TeacherDetailModel.fromApiJson(
        json,
        localId: teacher.id,
        localInstituteId: instituteId,
      );
    } on SocketException {
      throw Exception('Unable to connect to server.');
    } on TimeoutException {
      throw Exception('Request timeout.');
    } on FormatException {
      throw Exception('Invalid server response.');
    }
  }
}
