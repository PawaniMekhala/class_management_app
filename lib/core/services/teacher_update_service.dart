import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import 'token_storage_service.dart';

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
    debugPrint(response.body);

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message']);
    }

    return true;
  }
}
