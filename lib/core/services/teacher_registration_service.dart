import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../../models/teacher_registration_model.dart';
import 'token_storage_service.dart';

class TeacherRegistrationService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<Map<String, dynamic>>> searchExistingTeachers(
    String query,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));

    return [];
  }

  Future<Map<String, dynamic>> registerTeacher(
    TeacherRegistrationModel model,
  ) async {
    final token = await _tokenStorage.getAccessToken();

    final response = await http.post(
      Uri.parse(ApiConfig.createTeacher),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(model.toJson()),
    );

    debugPrint('========== TEACHER CREATED SUCCESSFULLY ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('Response: ${response.body}');

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Teacher registration failed');
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Teacher registration failed',
      );
    }

    final data = decoded['data']?['data'];

    if (data == null) {
      throw Exception('Invalid teacher registration response');
    }

    return {
      'id': data['id']?.toString(),
      'username': data['username']?.toString(),
      'temporaryPassword': data['temporaryPassword']?.toString(),
      'isExistingAccount': data['isExistingAccount'] ?? false,
      'smsQueued': data['smsQueued'] ?? false,
    };
  }
}
