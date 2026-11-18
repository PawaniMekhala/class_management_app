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
    // TO DO: BACKEND INTEGRATION
    //
    // GET /api/teachers/search?query={query}
    //
    // Search globally across IMS using:
    // NIC, mobile number, teacher number, or name.
    //
    // The backend must only return information the
    // current admin is authorized to access.

    await Future.delayed(const Duration(milliseconds: 300));

    // Global teacher search is not connected yet.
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

    // final teacherId = decoded['data']['data']['teacherId'];
    final teacherId = decoded['data']['data']['id'];

    return teacherId.toString();
  }
}
