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
    // debugPrint(response.body);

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
    // debugPrint(response.body);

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

  Future<ClassApiModel> getClassById(String classId) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final uri = Uri.parse(ApiConfig.classGetById)
        .replace(queryParameters: {'id': classId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== CLASS GET BY ID ClassApiService ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception('Unable to load class details.');
    }

    final body = jsonDecode(response.body);

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to load class details.'
            : 'Invalid server response.',
      );
    }

    final result = body['data']?['data'];

    if (result is! Map) {
      throw Exception('Invalid class details response.');
    }

    return ClassApiModel.fromJson(Map<String, dynamic>.from(result));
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
    // debugPrint(response.body);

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
    // debugPrint(response.body);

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

  Future<Map<String, dynamic>> updateClass({
    required Map<String, dynamic> requestBody,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final response = await http.post(
      Uri.parse(ApiConfig.classUpdate),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== CLASS UPDATE ==========');
    // debugPrint('Request Body: ${jsonEncode(requestBody)}');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to update class.'
            : 'Unable to update class.',
      );
    }

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Class update failed.'
            : 'Invalid server response.',
      );
    }

    final result = body['data'];

    if (result is! Map) {
      throw Exception('Invalid class update response.');
    }

    return Map<String, dynamic>.from(result);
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
    // debugPrint(response.body);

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
    // debugPrint(response.body);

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

  Future<void> setClassStatus({
    required String classId,
    required String status,
    required String reason,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final requestBody = {
      'classId': classId,
      'status': status,
      'reason': reason,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.classSetStatus),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== CLASS SET STATUS ==========');
    // debugPrint('Request Body: ${jsonEncode(requestBody)}');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to update class status.'
            : 'Unable to update class status.',
      );
    }

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Class status update failed.'
            : 'Invalid server response.',
      );
    }
  }

  Future<void> deleteClass(String classId) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final uri = Uri.parse(ApiConfig.classDelete)
        .replace(queryParameters: {'id': classId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== CLASS DELETE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to delete class.'
            : 'Unable to delete class.',
      );
    }

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Class deletion failed.'
            : 'Invalid server response.',
      );
    }
  }

  //Load class sessions
  Future<List<Map<String, dynamic>>> getSessions({
    required String from,
    required String to,
    String? hallId,
    String? teacherId,
    String? classId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final uri = Uri.parse(ApiConfig.classSessions).replace(
      queryParameters: {
        'from': from,
        'to': to,
        if (hallId != null && hallId.isNotEmpty) 'hallId': hallId,
        if (teacherId != null && teacherId.isNotEmpty) 'teacherId': teacherId,
        if (classId != null && classId.isNotEmpty) 'classId': classId,
      },
    );

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== CLASS SESSIONS ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to load sessions.'
            : 'Unable to load sessions.',
      );
    }

    final result = body['data']?['data'];

    if (result is! List) {
      throw Exception('Invalid sessions response.');
    }

    return result
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Find available halls for a session
  Future<List<Map<String, dynamic>>> getSessionAvailableHalls({
    required String sessionId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final uri = Uri.parse(ApiConfig.classSessionAvailableHalls)
        .replace(queryParameters: {'sessionId': sessionId});

    final response = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('========== SESSION AVAILABLE HALLS ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to load available halls.'
            : 'Unable to load available halls.',
      );
    }

    final result = body['data']?['data'];

    if (result is! List) {
      throw Exception('Invalid available halls response.');
    }

    return result
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Move a session to another hall
  Future<void> moveSession({
    required String sessionId,
    required String hallId,
    required String reason,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final requestBody = {
      'sessionId': sessionId,
      'hallId': hallId,
      'reason': reason,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.classMoveSession),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== MOVE SESSION ==========');
    debugPrint('Request Body: ${jsonEncode(requestBody)}');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to move session.'
            : 'Unable to move session.',
      );
    }
  }

  // Change the hall assigned to a class schedule
  Future<void> moveClassHall({
    required String classId,
    required String scheduleId,
    required String hallId,
    required String reason,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final requestBody = {
      'classId': classId,
      'scheduleId': scheduleId,
      'hallId': hallId,
      'reason': reason,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.classMoveClassHall),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== MOVE CLASS HALL ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to change class hall.'
            : 'Unable to change class hall.',
      );
    }
  }

  // Cancel a session
  Future<void> cancelSession({
    required String sessionId,
    required String reason,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    final requestBody = {'sessionId': sessionId, 'reason': reason};

    final response = await http.post(
      Uri.parse(ApiConfig.classCancelSession),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(requestBody),
    );

    debugPrint('========== CANCEL SESSION ==========');
    debugPrint('Request Body: ${jsonEncode(requestBody)}');
    debugPrint('HTTP Status: ${response.statusCode}');
    // debugPrint(response.body);

    final body = jsonDecode(response.body);

    if (response.statusCode != 200 || body['isSuccess'] != true) {
      throw Exception(
        body is Map
            ? body['message']?.toString() ?? 'Unable to cancel session.'
            : 'Unable to cancel session.',
      );
    }
  }

  //
}
