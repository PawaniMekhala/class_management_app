import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/student_registration_model.dart';
import 'token_storage_service.dart';
import '../config/api_config.dart';
import '../../models/student_registration_result.dart';

class StudentRegistrationService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  // Search for existing students across institutes.
  Future<List<Map<String, dynamic>>> searchExistingStudents(
    String query,
  ) async {
    final searchText = query.trim();

    if (searchText.length < 2) {
      throw Exception('Enter at least 2 characters to search.');
    }

    final accessToken = await _tokenStorage.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Please select an institute again.');
    }

    final uri = Uri.parse('https://mcleapi.dtl.lk/api/IMS/Student/Search')
        .replace(queryParameters: {'query': searchText});

    try {
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== STUDENT SEARCH API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid student search response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to search students.',
        );
      }

      // Assumes the same data -> data envelope as Student/GetAll.
      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic>) {
        throw Exception('Invalid search response data.');
      }

      final records = wrapper['data'];

      if (records is! List) {
        throw Exception('Invalid search results.');
      }

      final students = records.map((item) {
        final json = Map<String, dynamic>.from(item as Map);

        return <String, dynamic>{
          ...json,

          // Adapt API fields to the existing reusable UI.
          'name': json['fullName'] ?? json['name'],
          'student_code':
              json['number'] ??
              json['studentNo'] ??
              json['studentCode'] ??
              json['student_code'],
        };
      }).toList();

      debugPrint('Student search results: ${students.length}');

      return students;
    } on TimeoutException {
      throw Exception('Student search timed out.');
    } on FormatException {
      throw Exception('Invalid response from the server.');
    }
  }

  Future<StudentRegistrationResult> registerStudent(
    StudentRegistrationInput input,
  ) async {
    final accessToken = await _tokenStorage.getAccessToken();

    if (accessToken == null || accessToken.isEmpty) {
      throw Exception(
        'Your institute session is unavailable. Please select an institute again.',
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.createStudent),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
            body: jsonEncode(input.toJson()),
          )
          .timeout(const Duration(seconds: 30));

      Map<String, dynamic> decoded;

      try {
        decoded = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
      } on FormatException {
        throw Exception('Invalid response from the server.');
      } on TypeError {
        throw Exception('Unexpected response format from the server.');
      }

      debugPrint('========== STUDENT CREATED ==========');
      debugPrint('HTTP Status: ${response.body}');

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ??
              'Student registration failed (HTTP ${response.statusCode}).',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map || wrapper['data'] is! Map) {
        throw Exception('Invalid student registration response.');
      }

      final resultData = Map<String, dynamic>.from(wrapper['data'] as Map);

      final result = StudentRegistrationResult.fromJson(
        resultData,
        message:
            decoded['message']?.toString() ??
            'Student registered successfully.',
      );

      if (result.id.isEmpty) {
        throw Exception(
          'The server reported success but did not return a student ID.',
        );
      }

      return result;
    } on TimeoutException {
      throw Exception(
        'Registration timed out. Check the Students list before trying again.',
      );
    }
  }
}
