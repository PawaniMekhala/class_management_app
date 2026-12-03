import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../../models/enrollment_model.dart';
import 'token_storage_service.dart';

class EnrollmentService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<Map<String, String>> _getApiHeaders() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['isSuccess'] != true) {
      throw Exception(
        body['message']?.toString() ?? 'Enrollment API request failed.',
      );
    }

    return body;
  }

  Map<String, dynamic> _getData(Map<String, dynamic> body) {
    final data = body['data'];

    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return data['data'] as Map<String, dynamic>;
    }

    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Invalid enrollment API response.');
  }

  Future<List<EnrollmentModel>> getEnrollments(
    int instituteId, {
    String? status,
    String? search,
    String? classId,
    String? studentId,
  }) async {
    try {
      final queryParameters = <String, String>{};

      if (status != null && status.isNotEmpty) {
        queryParameters['status'] = status;
      }
      if (search != null && search.isNotEmpty) {
        queryParameters['search'] = search;
      }
      if (classId != null && classId.isNotEmpty) {
        queryParameters['classId'] = classId;
      }
      if (studentId != null && studentId.isNotEmpty) {
        queryParameters['studentId'] = studentId;
      }

      final uri = Uri.parse((ApiConfig.enrollmentGetAll))
          .replace(queryParameters: queryParameters);

      final response = await http.get(uri, headers: await _getApiHeaders());

      final body = _decodeResponse(response);
      final data = body['data'] as Map<String, dynamic>;
      final records = data['data'] as List<dynamic>? ?? [];

      return records
          .whereType<Map<String, dynamic>>()
          .map(EnrollmentModel.fromJson)
          .toList();
    } catch (e) {
      debugPrint('Get enrollments error: $e');
      rethrow;
    }
  }

  Future<EnrollmentModel> getEnrollmentById(String enrollmentId) async {
    try {
      final uri = Uri.parse(ApiConfig.enrollmentGetById)
          .replace(queryParameters: {'id': enrollmentId});

      final response = await http.get(uri, headers: await _getApiHeaders());

      final body = _decodeResponse(response);
      return EnrollmentModel.fromJson(_getData(body));
    } catch (e) {
      debugPrint('Get enrollment by ID error: $e');
      rethrow;
    }
  }

  Future<EnrollmentModel> enroll({
    required String studentId,
    required String classId,
    required String paymentPlanId,
    String? discountId,
    bool acceptWarnings = true,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.enroll),
        headers: await _getApiHeaders(),
        body: jsonEncode({
          'studentId': studentId,
          'classId': classId,
          'paymentPlanId': paymentPlanId,
          'discountId': discountId,
          'acceptWarnings': acceptWarnings,
        }),
      );

      final body = _decodeResponse(response);
      return EnrollmentModel.fromJson(_getData(body));
    } catch (e) {
      debugPrint('Enroll student error: $e');
      rethrow;
    }
  }

  Future<void> changePlan({
    required String enrollmentId,
    required String paymentPlanId,
    String? discountId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.enrollmentChangePlan),
        headers: await _getApiHeaders(),
        body: jsonEncode({
          'enrollmentId': enrollmentId,
          'paymentPlanId': paymentPlanId,
          'discountId': discountId,
        }),
      );

      _decodeResponse(response);
    } catch (e) {
      debugPrint('Change enrollment plan error: $e');
      rethrow;
    }
  }

  Future<EnrollmentModel> updateStatus(
    String enrollmentId,
    String status, {
    String? reason,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.enrollmentSetStatus),
        headers: await _getApiHeaders(),
        body: jsonEncode({
          'enrollmentId': enrollmentId,
          'status': status,
          'reason': reason,
        }),
      );

      _decodeResponse(response);

      return await getEnrollmentById(enrollmentId);
    } catch (e) {
      debugPrint('Update enrollment status error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> checkEnrollment({
    required String studentId,
    required String classId,
  }) async {
    try {
      final uri = Uri.parse(
        ApiConfig.enrollmentCheck,
      ).replace(queryParameters: {'studentId': studentId, 'classId': classId});

      final response = await http.get(uri, headers: await _getApiHeaders());

      final body = _decodeResponse(response);
      return _getData(body);
    } catch (e) {
      debugPrint('Check enrollment error: $e');
      rethrow;
    }
  }
}
