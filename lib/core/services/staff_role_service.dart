import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

import '../../models/staff_role_model.dart';
import '../config/api_config.dart';
import 'token_storage_service.dart';

class StaffRoleService {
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

  Future<List<StaffRoleModel>> getRoles(int instituteId) async {
    final token = await _getToken();

    final response = await http.get(
      Uri.parse(ApiConfig.roleGetAll),
      headers: _headers(token),
    );

    debugPrint('========== ROLE GET ALL ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('HTTP RESPONSE: ${response.body}');

    final body = _decodeResponse(response, 'Unable to load roles.');
    final result = body['data']?['data'];

    if (result is! List) {
      throw Exception('Invalid roles response.');
    }

    return result
        .whereType<Map>()
        .map(
          (json) => StaffRoleModel.fromJson(
            Map<String, dynamic>.from(json),
            instituteId: instituteId,
          ),
        )
        .toList();
  }

  Future<StaffRoleModel> getRoleById({
    required String roleId,
    int instituteId = 0,
  }) async {
    final token = await _getToken();

    final uri = Uri.parse(ApiConfig.roleGetById)
        .replace(queryParameters: {'id': roleId});

    final response = await http.get(uri, headers: _headers(token));

    final body = _decodeResponse(response, 'Unable to load role details.');
    final result = body['data']?['data'];

    debugPrint('========== ROLE GET BY ID ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('HTTP RESPONSE: ${response.body}');

    if (result is! Map) {
      throw Exception('Invalid role details response.');
    }

    return StaffRoleModel.fromJson(
      Map<String, dynamic>.from(result),
      instituteId: instituteId,
    );
  }

  Future<StaffRoleModel> createRole({
    required int instituteId,
    required String name,
    required String description,
    Map<String, Map<String, bool>>? permissions,
  }) async {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      throw Exception('Role name is required.');
    }

    final token = await _getToken();

    final apiPermissions = (permissions ?? {}).entries.map((entry) {
      final values = entry.value;

      return <String, dynamic>{
        'module': entry.key,
        'canView': values['View'] ?? false,
        'canCreate': values['Create'] ?? false,
        'canEdit': values['Edit'] ?? false,
        'canDelete': values['Delete'] ?? false,
        'canApprove': values['Approve'] ?? false,
      };
    }).toList();

    final requestBody = {
      'name': normalizedName,
      'description': description.trim(),
      'permissions': apiPermissions,
    };

    final response = await http.post(
      Uri.parse(ApiConfig.roleCreate),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    debugPrint('========== ROLE CREATE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    final body = _decodeResponse(response, 'Unable to create role.');
    final result = body['data']?['data'];

    final roleId = result?.toString();

    if (roleId == null || roleId.isEmpty) {
      throw Exception('Invalid role creation response.');
    }

    return StaffRoleModel(
      id: roleId,
      instituteId: instituteId,
      name: normalizedName,
      description: description.trim(),
      isSystemRole: false,
      permissions: permissions ?? {},
    );
  }

  Future<StaffRoleModel> updateRole(StaffRoleModel updatedRole) async {
    if (updatedRole.id.isEmpty) {
      throw Exception('Invalid role ID.');
    }

    final token = await _getToken();

    final requestBody = {
      'id': updatedRole.id,
      'name': updatedRole.name.trim(),
      'description': updatedRole.description.trim(),
      'permissions': updatedRole.toApiPermissions(),
    };

    final response = await http.post(
      Uri.parse(ApiConfig.roleUpdate),
      headers: _headers(token, json: true),
      body: jsonEncode(requestBody),
    );

    debugPrint('========== ROLE UPDATE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');
    debugPrint('HTTP RESPONSE: ${response.body}');

    _decodeResponse(response, 'Unable to update role.');

    return updatedRole;
  }

  Future<void> deleteRole({
    required int instituteId,
    required dynamic roleId,
  }) async {
    final id = roleId.toString();

    if (id.isEmpty) {
      throw Exception('Invalid role ID.');
    }

    final token = await _getToken();

    final uri = Uri.parse(ApiConfig.roleDelete)
        .replace(queryParameters: {'id': id});

    final response = await http.get(uri, headers: _headers(token));

    debugPrint('========== ROLE DELETE ==========');
    debugPrint('HTTP Status: ${response.statusCode}');

    _decodeResponse(response, 'Unable to delete role.');
  }
}
