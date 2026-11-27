// import '../../models/staff_role_model.dart';
// import '../constants/permission_constants.dart';

// class StaffRoleService {
//   // TO DO: BACKEND INTEGRATION
//   // Replace these records with the Roles and Permissions APIs.

//   static final List<StaffRoleModel> _roles = [
//     StaffRoleModel(
//       id: "1",
//       instituteId: 1,
//       name: 'Cashier',
//       description: 'Manage student payments and receipts.',
//       isSystemRole: true,
//       permissions: PermissionConstants.createPermissions(
//         allowed: {
//           'Dashboard': ['View'],
//           'Students': ['View'],
//           'Classes': ['View'],
//           'Enrollment': ['View'],
//           'Payments': ['View', 'Create', 'Edit'],
//           'Reports': ['View'],
//           'Notices': ['View'],
//         },
//       ),
//     ),
//     StaffRoleModel(
//       id: "2",
//       instituteId: 1,
//       name: 'Gate Officer',
//       description: 'Manage student entry and exit.',
//       isSystemRole: true,
//       permissions: PermissionConstants.createPermissions(
//         allowed: {
//           'Dashboard': ['View'],
//           'Students': ['View'],
//           'Classes': ['View'],
//           'Enrollment': ['View'],
//           'Attendance': ['View', 'Create', 'Edit'],
//         },
//       ),
//     ),
//     StaffRoleModel(
//       id: "3",
//       instituteId: 1,
//       name: 'Institute Admin',
//       description: 'Manage daily institute operations.',
//       isSystemRole: true,
//       permissions: PermissionConstants.createPermissions(
//         allowed: {
//           for (final module in PermissionConstants.modules)
//             module: PermissionConstants.actions,
//         },
//       ),
//     ),
//     StaffRoleModel(
//       id: "4",
//       instituteId: 1,
//       name: 'Learning Material Distributor',
//       description: 'Manage learning material distribution.',
//       isSystemRole: true,
//       permissions: PermissionConstants.createPermissions(
//         allowed: {
//           'Dashboard': ['View'],
//           'Students': ['View'],
//           'Classes': ['View'],
//           'Enrollment': ['View'],
//           'Tutes & materials': ['View', 'Create', 'Edit'],
//           'Notices': ['View'],
//         },
//       ),
//     ),
//     StaffRoleModel(
//       id: "5",
//       instituteId: 1,
//       name: 'Owner',
//       description: 'Manage the institute.',
//       isSystemRole: true,
//       permissions: PermissionConstants.createPermissions(
//         allowed: {
//           for (final module in PermissionConstants.modules)
//             module: PermissionConstants.actions,
//         },
//       ),
//     ),
//     StaffRoleModel(
//       id: "6",
//       instituteId: 1,
//       name: 'Front Desk',
//       description: 'Registers students and enrollments; read-only elsewhere.',
//       isSystemRole: false,
//       permissions: PermissionConstants.createPermissions(
//         allowed: {
//           'Dashboard': ['View'],
//           'Students': ['View', 'Create', 'Edit'],
//           'Classes': ['View'],
//           'Enrollment': ['View', 'Create', 'Edit'],
//           'Payments': ['View'],
//         },
//       ),
//     ),
//     StaffRoleModel(
//       id: "3",
//       instituteId: 2,
//       name: 'Institute Admin',
//       description: 'Manage daily institute operations.',
//       isSystemRole: true,
//       permissions: PermissionConstants.createPermissions(
//         allowed: {
//           for (final module in PermissionConstants.modules)
//             module: PermissionConstants.actions,
//         },
//       ),
//     ),
//   ];

//   // TO DO: BACKEND INTEGRATION
//   // The backend must create these roles when an institute is registered.
//   // This method is only for the dummy frontend implementation.

//   void _ensureDefaultRoles(int instituteId) {
//     for (final roleName in ['Owner', 'Institute Admin']) {
//       final index = _roles.indexWhere(
//         (role) =>
//             role.instituteId == instituteId &&
//             role.name == roleName &&
//             role.isSystemRole,
//       );

//       final fullPermissions = PermissionConstants.createPermissions(
//         allowed: {
//           for (final module in PermissionConstants.modules)
//             module: PermissionConstants.actions,
//         },
//       );

//       if (index != -1) {
//         // Keep protected roles at full access.
//         _roles[index] = _roles[index].copyWith(permissions: fullPermissions);
//         continue;
//       }

//       final nextId = _roles.isEmpty
//           ? 1
//           : _roles.map((role) => role.id).reduce((a, b) => a > b ? a : b) + 1;

//       _roles.add(
//         StaffRoleModel(
//           id: nextId,
//           instituteId: instituteId,
//           name: roleName,
//           description: roleName == 'Owner'
//               ? 'Full access to institute management.'
//               : 'Full access to institute operations.',
//           isSystemRole: true,
//           permissions: fullPermissions,
//         ),
//       );
//     }
//   }

//   Future<List<StaffRoleModel>> getRoles(int instituteId) async {
//     await Future.delayed(const Duration(milliseconds: 250));

//     // Ensure every institute has Owner and Institute Admin roles.
//     _ensureDefaultRoles(instituteId);

//     return _roles.where((role) => role.instituteId == instituteId).toList();
//   }

//   Future<StaffRoleModel> createRole({
//     required int instituteId,
//     required String name,
//     required String description,
//   }) async {
//     await Future.delayed(const Duration(milliseconds: 250));

//     final normalizedName = name.trim();

//     if (normalizedName.isEmpty) {
//       throw Exception('Role name is required.');
//     }

//     final alreadyExists = _roles.any(
//       (role) =>
//           role.instituteId == instituteId &&
//           role.name.toLowerCase() == normalizedName.toLowerCase(),
//     );

//     if (alreadyExists) {
//       throw Exception('A role with this name already exists.');
//     }

//     final nextId = _roles.isEmpty
//         ? 1
//         : _roles.map((role) => role.id).reduce((a, b) => a > b ? a : b) + 1;

//     final role = StaffRoleModel(
//       id: nextId,
//       instituteId: instituteId,
//       name: normalizedName,
//       description: description.trim(),
//       isSystemRole: false,
//       permissions: PermissionConstants.emptyPermissions(),
//     );

//     _roles.add(role);

//     return role;
//   }

//   // TO DO: BACKEND INTEGRATION
//   // Replace with Update Role and Permissions API.
//   Future<StaffRoleModel> updateRole(StaffRoleModel updatedRole) async {
//     await Future.delayed(const Duration(milliseconds: 300));

//     final index = _roles.indexWhere(
//       (role) =>
//           role.id == updatedRole.id &&
//           role.instituteId == updatedRole.instituteId,
//     );

//     final existingRole = _roles[index];

//     if (index == -1) {
//       throw Exception('Role not found.');
//     }

//     // Protect Owner and Institute Admin.
//     if (existingRole.isProtected) {
//       throw Exception('Owner and Institute Admin roles cannot be modified.');
//     }

//     final duplicateName = _roles.any(
//       (role) =>
//           role.id != updatedRole.id &&
//           role.instituteId == updatedRole.instituteId &&
//           role.name.toLowerCase() == updatedRole.name.trim().toLowerCase(),
//     );

//     if (duplicateName) {
//       throw Exception('A role with this name already exists.');
//     }

//     final savedRole = updatedRole.copyWith(
//       permissions: PermissionConstants.copyPermissions(updatedRole.permissions),
//     );

//     _roles[index] = savedRole;

//     return savedRole;
//   }

//   // TO DO: BACKEND INTEGRATION
//   // Replace with the Delete Role API.
//   //
//   // The backend must:
//   // 1. Verify that the user has permission to delete roles.
//   // 2. Reject deletion of Owner and Institute Admin.
//   // 3. Reject deletion when staff members are assigned.
//   // 4. Delete the role only from the selected institute.

//   Future<void> deleteRole({
//     required int instituteId,
//     required int roleId,
//   }) async {
//     await Future.delayed(const Duration(milliseconds: 300));

//     final index = _roles.indexWhere(
//       (role) => role.id == roleId && role.instituteId == instituteId,
//     );

//     if (index == -1) {
//       throw Exception('Role not found.');
//     }

//     final role = _roles[index];

//     if (role.isProtected) {
//       throw Exception('Owner and Institute Admin roles cannot be deleted.');
//     }

//     _roles.removeAt(index);
//   }
// }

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
