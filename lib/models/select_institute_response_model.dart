import 'module_permission_model.dart';

class SelectInstituteResponseModel {
  final String accessToken;
  final String refreshToken;
  final String expiresAt;
  final bool mustChangePassword;

  // Permissions returned by Select Institute API.
  final List<ModulePermissionModel> permissions;

  SelectInstituteResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.mustChangePassword,
    required this.permissions,
  });

  factory SelectInstituteResponseModel.fromJson(Map<String, dynamic> json) {
    final permissionsJson = json['permissions'];

    if (permissionsJson is! List) {
      throw const FormatException(
        'Institute permissions are missing or invalid.',
      );
    }

    return SelectInstituteResponseModel(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      expiresAt: json['expiresAt'] as String,
      mustChangePassword: json['mustChangePassword'] == true,

      permissions: permissionsJson.map((item) {
        return ModulePermissionModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList(),
    );
  }
}
