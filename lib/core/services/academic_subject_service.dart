import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/academic_subject_model.dart';

class AcademicSubjectService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<AcademicSubjectModel>> getSubjects(int instituteId) async {
    final token = await _tokenStorage.getAccessToken();

    final response = await http.get(
      Uri.parse(ApiConfig.subjectsGetAll),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint("========== SUBJECT GET ALL ==========");
    debugPrint("HTTP Status: ${response.statusCode}");
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Failed to load subjects');
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to load subjects');
    }

    final List<dynamic> data = decoded['data']['data'];

    return data.map((json) => AcademicSubjectModel.fromJson(json)).toList();
  }

  Future<AcademicSubjectModel> getSubjectById(String subjectId) async {
    final token = await _tokenStorage.getAccessToken();

    final uri = Uri.parse(ApiConfig.subjectGetById)
        .replace(queryParameters: {'id': subjectId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint("========== SUBJECT GET BY ID ==========");
    debugPrint("HTTP Status: ${response.statusCode}");
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Failed to load subject details');
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to load subject');
    }

    final subjectData = decoded['data']['data'];

    return AcademicSubjectModel.fromJson(subjectData);
  }

  Future<AcademicSubjectModel> saveSubject(AcademicSubjectModel subject) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final isUpdate = subject.id.isNotEmpty;

    final url = isUpdate ? ApiConfig.subjectUpdate : ApiConfig.subjectCreate;

    final body = {
      if (isUpdate) 'id': subject.id,
      'name': subject.name,
      'code': subject.code,
      'subjectType': subject.subjectType,
      'educationCategory': subject.educationCategory,
      'masterSubjectId': isUpdate
          ? subject.masterSubjectId
          : subject.masterSubjectId ?? '',
      'description': subject.description,
    };

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    debugPrint(
      isUpdate
          ? '========== UPDATE SUBJECT =========='
          : '========== CREATE SUBJECT ==========',
    );
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        isUpdate ? 'Failed to update subject' : 'Failed to create subject',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(
        decoded['message'] ??
            (isUpdate
                ? 'Unable to update subject'
                : 'Unable to create subject'),
      );
    }

    return subject;
  }

  Future<void> deleteSubject(int instituteId, String subjectId) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final uri = Uri.parse(ApiConfig.subjectDelete)
        .replace(queryParameters: {'id': subjectId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== DELETE SUBJECT ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    // if (response.statusCode != 200) {
    //   throw Exception('Failed to delete subject');
    // }
    if (response.statusCode != 200) {
      final decoded = jsonDecode(response.body);

      throw Exception(decoded['message'] ?? 'Failed to delete subject');
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to delete subject');
    }
  }
}
