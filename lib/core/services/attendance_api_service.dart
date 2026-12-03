import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'token_storage_service.dart';
import '../../models/attendance_api_model.dart';

class AttendanceApiService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<Map<String, String>> _headers({bool jsonContent = false}) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      if (jsonContent) 'Content-Type': 'application/json',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception('The server returned an invalid response.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response format from server.');
    }

    if (decoded['isSuccess'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Attendance request failed.',
      );
    }

    return decoded;
  }

  dynamic _getResponseData(Map<String, dynamic> decoded) {
    dynamic data = decoded['data'];

    if (data is Map && data.containsKey('data')) {
      data = data['data'];
    }

    return data;
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw Exception('Unexpected attendance data format.');
  }

  List<dynamic> _asList(dynamic value) {
    if (value is List) return value;
    throw Exception('Unexpected attendance list format.');
  }

  Exception _httpError(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map) {
        return Exception(decoded['message']?.toString() ?? fallback);
      }
    } catch (_) {}

    switch (response.statusCode) {
      case 401:
        return Exception('Session expired. Please log in again.');
      case 403:
        return Exception('You are not allowed to perform this action.');
      case 404:
        return Exception('The requested attendance record was not found.');
      case 409:
        return Exception(
          'This attendance action cannot be completed. Please check the session status.',
        );
      default:
        return Exception('$fallback (HTTP ${response.statusCode})');
    }
  }

  Future<AttendanceScanModel> scanStudent(String qrCode) async {
    final uri = Uri.parse(ApiConfig.attendanceScan)
        .replace(queryParameters: {'qr': qrCode});

    final response = await http.get(uri, headers: await _headers());

    debugPrint('========== ATTENDANCE SCAN ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw _httpError(response, 'Failed to scan student.');
    }

    final decoded = _decodeResponse(response);
    final data = _asMap(_getResponseData(decoded));

    return AttendanceScanModel.fromJson(data);
  }

  Future<AttendanceCheckInModel> checkIn({
    required String qrCode,
    String? studentId,
    required String classSessionId,
    bool allowOverLimit = false,
  }) async {
    final body = <String, dynamic>{
      'qrCode': qrCode,
      'classSessionId': classSessionId,
      'allowOverLimit': allowOverLimit,
    };

    if (studentId != null && studentId.isNotEmpty) {
      body['studentId'] = studentId;
    }

    final response = await http.post(
      Uri.parse(ApiConfig.attendanceCheckIn),
      headers: await _headers(jsonContent: true),
      body: jsonEncode(body),
    );

    debugPrint('========== ATTENDANCE CHECK-IN ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw _httpError(response, 'Student check-in failed.');
    }

    final decoded = _decodeResponse(response);
    final data = _asMap(_getResponseData(decoded));

    return AttendanceCheckInModel.fromJson(data);
  }

  Future<AttendanceCheckOutModel> checkOut({
    required String qrCode,
    String? studentId,
    required String reason,
    String? remarks,
  }) async {
    final body = <String, dynamic>{
      'qrCode': qrCode,
      'reason': reason,
      'remarks': remarks ?? '',
    };

    if (studentId != null && studentId.isNotEmpty) {
      body['studentId'] = studentId;
    }

    final response = await http.post(
      Uri.parse(ApiConfig.attendanceCheckOut),
      headers: await _headers(jsonContent: true),
      body: jsonEncode(body),
    );

    debugPrint('========== ATTENDANCE CHECK-OUT ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw _httpError(response, 'Student check-out failed.');
    }

    final decoded = _decodeResponse(response);
    final data = _asMap(_getResponseData(decoded));

    return AttendanceCheckOutModel.fromJson(data);
  }

  Future<List<AttendanceSessionModel>> getSessions({
    required DateTime date,
  }) async {
    final dateString =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    final uri = Uri.parse(ApiConfig.attendanceSessions)
        .replace(queryParameters: {'date': dateString});

    final response = await http.get(uri, headers: await _headers());

    debugPrint('========== ATTENDANCE SESSIONS ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw _httpError(response, 'Failed to load attendance sessions.');
    }

    final decoded = _decodeResponse(response);
    final data = _asList(_getResponseData(decoded));

    return data.map((item) {
      return AttendanceSessionModel.fromJson(_asMap(item));
    }).toList();
  }

  Future<List<AttendanceRosterStudentModel>> getSessionRoster({
    required String classSessionId,
  }) async {
    final uri = Uri.parse(ApiConfig.attendanceSession)
        .replace(queryParameters: {'classSessionId': classSessionId});

    final response = await http.get(uri, headers: await _headers());

    debugPrint('========== ATTENDANCE SESSION ROSTER ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw _httpError(response, 'Failed to load session roster.');
    }

    final decoded = _decodeResponse(response);
    final data = _getResponseData(decoded);

    final map = _asMap(data);
    final students = _asList(map['students']);

    return students.map((item) {
      return AttendanceRosterStudentModel.fromJson(_asMap(item));
    }).toList();
  }

  Future<List<dynamic>> getInsideStudents({String? classSessionId}) async {
    final uri = Uri.parse(ApiConfig.attendanceInside).replace(
      queryParameters: {
        if (classSessionId != null && classSessionId.isNotEmpty)
          'classSessionId': classSessionId,
      },
    );

    final response = await http.get(uri, headers: await _headers());

    debugPrint('========== ATTENDANCE INSIDE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw _httpError(response, 'Failed to load inside students.');
    }

    final decoded = _decodeResponse(response);
    return _asList(_getResponseData(decoded));
  }

  Future<Map<String, dynamic>> endClass({
    required String classSessionId,
  }) async {
    final response = await http.post(
      Uri.parse(ApiConfig.attendanceEndClass),
      headers: await _headers(jsonContent: true),
      body: jsonEncode({'classSessionId': classSessionId}),
    );

    debugPrint('========== END ATTENDANCE CLASS ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    if (response.statusCode != 200) {
      throw _httpError(response, 'Failed to end class.');
    }

    final decoded = _decodeResponse(response);
    return _asMap(_getResponseData(decoded));
  }
}
