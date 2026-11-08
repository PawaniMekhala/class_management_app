import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/student_model.dart';
import 'token_storage_service.dart';

class StudentService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  // Future<List<StudentModel>> getStudents(int instituteId) async {
  Future<List<StudentModel>> getStudents(
    int instituteId, {
    String? search,
  }) async {
    try {
      // Use the institute-level token saved by SelectInstitute.
      final accessToken = await _tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception(
          'Institute session missing. Please select an institute again.',
        );
      }

      // final uri = Uri.parse('https://mcleapi.dtl.lk/api/IMS/Student/GetAll');
      final query = search?.trim() ?? '';

      final uri = Uri.parse('https://mcleapi.dtl.lk/api/IMS/Student/GetAll')
          .replace(queryParameters: query.isEmpty ? null : {'search': query});

      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== STUDENTS GET ALL API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid students response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load students.',
        );
      }

      // API response: data -> data -> student list.
      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic>) {
        throw Exception('Student response data is missing.');
      }

      final studentData = wrapper['data'];

      if (studentData is! List) {
        throw Exception('Invalid student list.');
      }

      final students = studentData.asMap().entries.map((entry) {
        final studentJson = Map<String, dynamic>.from(entry.value as Map);

        return StudentModel.fromApiJson(
          studentJson,
          localId: entry.key + 1,
          localInstituteId: instituteId,
        );
      }).toList();

      debugPrint('Students API loaded successfully');
      debugPrint('Number of students: ${students.length}');

      return students;
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Student request timed out.');
    } on FormatException {
      throw Exception('Invalid JSON response from the server.');
    }
  }
}
