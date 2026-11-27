// class StaffRoleModel {
//   final int id;
//   final int instituteId;
//   final String name;
//   final String description;
//   final bool isSystemRole;
//   // final int moduleCount;

//   // Module name -> permission name -> allowed/denied
//   final Map<String, Map<String, bool>> permissions;

//   const StaffRoleModel({
//     required this.id,
//     required this.instituteId,
//     required this.name,
//     required this.description,
//     required this.isSystemRole,
//     // required this.moduleCount,
//     required this.permissions,
//   });

//   int get moduleCount {
//     return permissions.values
//         .where(
//           (modulePermissions) =>
//               modulePermissions.values.any((allowed) => allowed),
//         )
//         .length;
//   }

//   bool get isProtected =>
//       isSystemRole &&
//       (name.toLowerCase() == 'owner' ||
//           name.toLowerCase() == 'institute admin');

//   StaffRoleModel copyWith({
//     String? name,
//     String? description,
//     Map<String, Map<String, bool>>? permissions,
//   }) {
//     return StaffRoleModel(
//       id: id,
//       instituteId: instituteId,
//       name: name ?? this.name,
//       description: description ?? this.description,
//       isSystemRole: isSystemRole,
//       permissions: permissions ?? this.permissions,
//     );
//   }
// }

class StaffRoleModel {
  final String id;
  final int instituteId;
  final String name;
  final String description;
  final bool isSystemRole;

  // Module name -> permission name -> allowed/denied
  final Map<String, Map<String, bool>> permissions;

  const StaffRoleModel({
    required this.id,
    required this.instituteId,
    required this.name,
    required this.description,
    required this.isSystemRole,
    required this.permissions,
  });

  int get moduleCount {
    return permissions.values
        .where(
          (modulePermissions) =>
              modulePermissions.values.any((allowed) => allowed),
        )
        .length;
  }

  bool get isProtected =>
      isSystemRole &&
      (name.toLowerCase() == 'owner' ||
          name.toLowerCase() == 'institute admin');

  factory StaffRoleModel.fromJson(
    Map<String, dynamic> json, {
    int instituteId = 0,
  }) {
    final Map<String, Map<String, bool>> parsedPermissions = {};

    final permissionList = json['permissions'];

    if (permissionList is List) {
      for (final item in permissionList) {
        if (item is! Map<String, dynamic>) continue;

        final module = item['module']?.toString();
        if (module == null || module.isEmpty) continue;

        parsedPermissions[module] = {
          'View': item['canView'] == true,
          'Create': item['canCreate'] == true,
          'Edit': item['canEdit'] == true,
          'Delete': item['canDelete'] == true,
          'Approve': item['canApprove'] == true,
        };
      }
    }

    return StaffRoleModel(
      id: json['id']?.toString() ?? '',
      instituteId: instituteId,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isSystemRole: json['isSystem'] == true,
      permissions: parsedPermissions,
    );
  }

  List<Map<String, dynamic>> toApiPermissions() {
    return permissions.entries.map((entry) {
      final values = entry.value;

      return {
        'module': entry.key,
        'canView': values['View'] ?? false,
        'canCreate': values['Create'] ?? false,
        'canEdit': values['Edit'] ?? false,
        'canDelete': values['Delete'] ?? false,
        'canApprove': values['Approve'] ?? false,
      };
    }).toList();
  }

  StaffRoleModel copyWith({
    String? name,
    String? description,
    Map<String, Map<String, bool>>? permissions,
  }) {
    return StaffRoleModel(
      id: id,
      instituteId: instituteId,
      name: name ?? this.name,
      description: description ?? this.description,
      isSystemRole: isSystemRole,
      permissions: permissions ?? this.permissions,
    );
  }
}
