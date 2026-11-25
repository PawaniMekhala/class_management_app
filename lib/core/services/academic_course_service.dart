import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/academic_course_api_model.dart';

class AcademicCourseService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  // GET ALL COURSES
  Future<List<AcademicCourseApiModel>> getCourses() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final response = await http.get(
      Uri.parse(ApiConfig.coursesGetAll),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== COURSE GET ALL ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Failed to load courses');
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to load courses');
    }

    final List<dynamic> data = decoded['data']['data'];

    return data.map((json) => AcademicCourseApiModel.fromJson(json)).toList();
  }

  // GET COURSE BY ID
  Future<AcademicCourseApiModel> getCourseById(String courseId) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final uri = Uri.parse(ApiConfig.courseGetById)
        .replace(queryParameters: {'id': courseId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== COURSE GET BY ID ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Failed to load course details');
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to load course');
    }

    final courseData = decoded['data']['data'];

    return AcademicCourseApiModel.fromJson(courseData);
  }

  // CREATE OR UPDATE COURSE
  Future<AcademicCourseApiModel> saveCourse(
    AcademicCourseApiModel course,
  ) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final isUpdate = course.id.isNotEmpty;

    final url = isUpdate ? ApiConfig.courseUpdate : ApiConfig.courseCreate;

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(course.toJson()),
    );

    debugPrint(
      isUpdate
          ? '========== UPDATE COURSE =========='
          : '========== CREATE COURSE ==========',
    );
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        isUpdate ? 'Failed to update course' : 'Failed to create course',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(
        decoded['message'] ??
            (isUpdate ? 'Unable to update course' : 'Unable to create course'),
      );
    }

    return course;
  }

  // DELETE COURSE
  Future<void> deleteCourse(String courseId) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired.');
    }

    final uri = Uri.parse(ApiConfig.courseDelete)
        .replace(queryParameters: {'id': courseId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== DELETE COURSE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      final decoded = jsonDecode(response.body);
      throw Exception(decoded['message'] ?? 'Failed to delete course');
    }

    final decoded = jsonDecode(response.body);

    if (decoded['isSuccess'] != true) {
      throw Exception(decoded['message'] ?? 'Unable to delete course');
    }
  }
}
