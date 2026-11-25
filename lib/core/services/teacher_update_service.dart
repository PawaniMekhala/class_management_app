import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/teacher_detail_model.dart';

class TeacherUpdateService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<bool> updateTeacher(Map<String, dynamic> body) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.teacherUpdate),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );

    debugPrint('========== UPDATE TEACHER ==========');
    debugPrint(jsonEncode(body));
    debugPrint('Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Teacher update failed.');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response.');
    }

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to update teacher.');
    }

    return true;
  }

  Future<TeacherDetailModel> getTeacherById({
    required String teacherId,
    required int localId,
    required int instituteId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final uri = Uri.parse(ApiConfig.teacherGetById)
        .replace(queryParameters: {'teacherId': teacherId.toString()});

    final response = await http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    debugPrint('========== GET TEACHER BY ID ==========');
    debugPrint('Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Unable to load teacher details.');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> || decoded['isSuccess'] != true) {
      throw Exception(
        decoded is Map
            ? decoded['message']?.toString() ?? 'Unable to load teacher.'
            : 'Invalid server response.',
      );
    }

    final teacherData = decoded['data']?['data'];

    if (teacherData is! Map<String, dynamic>) {
      throw Exception('Teacher information is missing.');
    }

    return TeacherDetailModel.fromApiJson(
      teacherData,
      localId: localId,
      localInstituteId: instituteId,
    );
  }
}
