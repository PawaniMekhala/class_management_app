import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../models/staff_model.dart';
import '../config/api_config.dart';
import 'token_storage_service.dart';

class StaffService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<String> _getToken() async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('Session expired. Please log in again.');
    }

    return token;
  }

  Map<String, String> _headers(String token, {bool json = false}) {
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
    };
  }

  dynamic _decodeResponse(http.Response response, String fallback) {
    final dynamic body;

    try {
      body = jsonDecode(response.body);
    } catch (_) {
      throw Exception('Invalid server response.');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        body is Map ? body['message']?.toString() ?? fallback : fallback,
      );
    }

    if (body is! Map || body['isSuccess'] != true) {
      throw Exception(
        body is Map ? body['message']?.toString() ?? fallback : fallback,
      );
    }

    return body;
  }

  // Get all staff members.
  Future<List<StaffModel>> getStaff(
    int instituteId, {
    String? search,
    String? status,
  }) async {
    final token = await _getToken();

    final queryParameters = <String, String>{};

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (status != null && status.trim().isNotEmpty) {
      queryParameters['status'] = status.trim();
    }

    final uri = Uri.parse(ApiConfig.staffGetAll).replace(
      queryParameters: queryParameters.isEmpty ? null : queryParameters,
    );

    final response = await http.get(uri, headers: _headers(token));

    debugPrint('========== STAFF GET ALL ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    final body = _decodeResponse(response, 'Unable to load staff.');
    final result = body['data']?['data'];

    if (result is! List) {
      throw Exception('Invalid staff response.');
    }

    return result
        .whereType<Map>()
        .map(
          (json) => StaffModel.fromJson(
            Map<String, dynamic>.from(json),
            instituteId: instituteId,
          ),
        )
        .toList();
  }

  // Get one staff member by backend GUID.
  Future<StaffModel> getStaffById({
    required String staffId,
    int instituteId = 0,
  }) async {
    if (staffId.isEmpty) {
      throw Exception('Invalid staff ID.');
    }

    final token = await _getToken();

    final uri = Uri.parse(ApiConfig.staffGetById)
        .replace(queryParameters: {'id': staffId});

    final response = await http.get(uri, headers: _headers(token));

    final body = _decodeResponse(response, 'Unable to load staff details.');

    final result = body['data']?['data'];

    if (result is! Map) {
      throw Exception('Invalid staff details response.');
    }

    return StaffModel.fromJson(
      Map<String, dynamic>.from(result),
      instituteId: instituteId,
    );
  }

  // Create a staff member.
  Future<Map<String, dynamic>> createStaff({
    required int instituteId,
    required String name,
    required String mobile,
    required String email,
    required String role,
    required String roleId,
    String? designation,
    String? nic,
    bool sendCredentialsBySms = true,
  }) async {
    if (roleId.isEmpty) {
      throw Exception('Please select a valid staff role.');
    }

    final token = await _getToken();

    final requestBody = {
      'fullName': name.trim(),
      'email': email.trim(),
      'mobile': mobile.trim(),
      'nic': nic,
      'roleId': roleId,
      'designation': designation?.trim() ?? '',
      'sendCredentialsBySms': sendCredentialsBySms,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.staffCreate),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    debugPrint('========== STAFF CREATE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    final body = _decodeResponse(response, 'Unable to register staff.');
    final result = body['data']?['data'];

    if (result is! Map) {
      throw Exception('Invalid staff creation response.');
    }

    final creationResult = Map<String, dynamic>.from(result);

    if (creationResult['id'] == null ||
        creationResult['id'].toString().isEmpty) {
      throw Exception('Staff was created, but the returned ID is missing.');
    }

    return creationResult;
  }

  // Update an existing staff member.
  Future<StaffModel> updateStaff(StaffModel updatedStaff) async {
    if (updatedStaff.apiId.isEmpty) {
      throw Exception('Invalid staff ID.');
    }

    if (updatedStaff.roleId.isEmpty) {
      throw Exception('Please select a valid staff role.');
    }

    final token = await _getToken();

    final requestBody = {
      'id': updatedStaff.apiId,
      'fullName': updatedStaff.name.trim(),
      'email': updatedStaff.email?.trim() ?? '',
      'mobile': updatedStaff.mobile.trim(),
      'nic': updatedStaff.nic,
      'roleId': updatedStaff.roleId,
      'designation': updatedStaff.designation?.trim() ?? '',
      'sendCredentialsBySms': false,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.staffUpdate),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    debugPrint('========== STAFF UPDATE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    _decodeResponse(response, 'Unable to update staff.');

    return updatedStaff;
  }

  // Activate or disable a staff member.
  Future<void> setStaffStatus({
    required String staffId,
    required String status,
  }) async {
    if (staffId.trim().isEmpty) {
      throw Exception('Invalid staff ID.');
    }

    if (status != 'Active' && status != 'Disabled') {
      throw Exception('Invalid staff status.');
    }

    final token = await _getToken();

    final requestBody = {'id': staffId, 'status': status};

    final response = await http.post(
      Uri.parse(ApiConfig.staffSetStatus),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    debugPrint('========== STAFF SET STATUS ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    _decodeResponse(response, 'Unable to update staff status.');
  }

  // Reset a staff member's password.
  Future<Map<String, dynamic>> resetStaffPassword({
    required String staffId,
  }) async {
    if (staffId.trim().isEmpty) {
      throw Exception('Invalid staff ID.');
    }

    final token = await _getToken();

    final uri = Uri.parse(ApiConfig.staffResetPassword)
        .replace(queryParameters: {'id': staffId});

    final response = await http.post(uri, headers: _headers(token));

    debugPrint('========== STAFF RESET PASSWORD ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    final body = _decodeResponse(response, 'Unable to reset staff password.');

    final result = body['data']?['data'];

    if (result is! Map) {
      throw Exception('Invalid password reset response.');
    }

    return Map<String, dynamic>.from(result);
  }
}
