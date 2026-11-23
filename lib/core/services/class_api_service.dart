import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../models/class_api_model.dart';
import '../../models/class_model.dart';
import '../mappers/class_mapper.dart';
import '../config/api_config.dart';
import 'token_storage_service.dart';

class ClassApiService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  // Returns API models directly.
  Future<List<ClassApiModel>> getApiClasses({
    String? search,
    String? status,
    String? category,
    String? subjectId,
    String? teacherId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final uri = Uri.parse(ApiConfig.classGetAll).replace(
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (category != null && category.isNotEmpty) 'category': category,
        if (subjectId != null && subjectId.isNotEmpty) 'subjectId': subjectId,
        if (teacherId != null && teacherId.isNotEmpty) 'teacherId': teacherId,
      },
    );

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    debugPrint('========== CLASS API GET ALL ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Unable to load classes');
    }

    final body = jsonDecode(response.body);

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to load classes'
            : 'Invalid server response',
      );
    }

    final data = body['data'];
    final list = data is Map ? data['data'] : null;

    if (list is! List) {
      throw Exception('Invalid class list response');
    }

    return list
        .whereType<Map>()
        .map((json) => ClassApiModel.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  // OLD: Temporarily retained for existing screens.
  Future<List<InstituteClass>> getClasses({
    String? search,
    String? status,
    String? category,
    String? subjectId,
    String? teacherId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    final uri = Uri.parse(ApiConfig.classGetAll).replace(
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null && status.isNotEmpty) 'status': status,
        if (category != null && category.isNotEmpty) 'category': category,
        if (subjectId != null && subjectId.isNotEmpty) 'subjectId': subjectId,
        if (teacherId != null && teacherId.isNotEmpty) 'teacherId': teacherId,
      },
    );

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    debugPrint('========== CLASS GET ALL ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Unable to load classes');
    }

    final body = jsonDecode(response.body);
    final List list = body['data']['data'];

    return list.map((json) {
      final apiModel = ClassApiModel.fromJson(json);
      return ClassMapper.fromApi(apiModel);
    }).toList();
  }

  Future<Map<String, dynamic>> checkSchedule({
    String? classId,
    String? teacherId,
    required int maxStudents,
    required DateTime startDate,
    DateTime? endDate,
    required List<Map<String, dynamic>> schedules,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    String formatDate(DateTime date) {
      return '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
    }

    final requestBody = {
      'classId': classId,
      'teacherId': teacherId,
      'maxStudents': maxStudents,
      'startDate': formatDate(startDate),
      'endDate': endDate == null ? null : formatDate(endDate),
      'schedules': schedules,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.classCheckSchedule),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== CLASS CHECK SCHEDULE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Unable to check class schedule');
    }

    final body = jsonDecode(response.body);

    if (body['isSuccess'] != true) {
      throw Exception(body['message'] ?? 'Schedule validation failed');
    }

    final result = body['data']?['data'];

    if (result == null) {
      throw Exception('Invalid schedule check response');
    }

    return Map<String, dynamic>.from(result);
  }

  Future<Map<String, dynamic>> createClass({
    required Map<String, dynamic> requestBody,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.classCreate),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== CLASS CREATE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to create class.'
            : 'Unable to create class.',
      );
    }

    if (body is! Map<String, dynamic> || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Class creation failed.'
            : 'Invalid server response.',
      );
    }

    final result = body['data'];

    if (result is! Map<String, dynamic>) {
      throw Exception('Invalid class creation response.');
    }

    return result;
  }

  Future<void> assignTeacher({
    required String classId,
    required String teacherId,
    required bool isPrimary,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final requestBody = {
      'classId': classId,
      'teacherId': teacherId,
      'isPrimary': isPrimary,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.classAssignTeacher),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== ASSIGN TEACHER ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to assign teacher.'
            : 'Unable to assign teacher.',
      );
    }

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Teacher assignment failed.'
            : 'Invalid server response.',
      );
    }
  }

  Future<void> removeTeacher({
    required String classId,
    required String teacherId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final uri = Uri.parse(ApiConfig.classRemoveTeacher)
        .replace(queryParameters: {'classId': classId, 'teacherId': teacherId});

    final response = await http.post(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== REMOVE TEACHER ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to remove teacher.'
            : 'Unable to remove teacher.',
      );
    }

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Teacher removal failed.'
            : 'Invalid server response.',
      );
    }
  }
}
