import 'dart:convert';

import 'package:http/http.dart' as http;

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

  Future<String> registerTeacher(TeacherRegistrationModel model) async {
    final token = await _tokenStorage.getAccessToken();

    final response = await http.post(
      Uri.parse((ApiConfig.createTeacher)),

      headers: {
        'Accept': 'application/json',
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },

      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Teacher registration failed");
    }
    final decoded = jsonDecode(response.body);

    final teacherId = decoded['data']['data']['id'];

    return teacherId.toString();
  }
}
