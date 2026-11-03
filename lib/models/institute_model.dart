class InstituteModel {
  // Existing demo ID, used by current screens.
  final int id;

  // Actual institute GUID returned by the backend.
  final String? apiInstituteId;

  final String name;
  final String role;
  final String company;

  // Required when calling SelectInstitute API.
  final String? accessType;

  final String? roleCode;
  final String? roleId;
  final String? profileId;

  const InstituteModel({
    required this.id,
    required this.name,
    required this.role,
    required this.company,
    this.apiInstituteId,
    this.accessType,
    this.roleCode,
    this.roleId,
    this.profileId,
  });

  factory InstituteModel.fromJson(
    Map<String, dynamic> json, {
    required int localId,
  }) {
    return InstituteModel(
      id: localId,
      apiInstituteId: json['instituteId']?.toString(),
      name: json['instituteName']?.toString() ?? '',
      role:
          json['roleName']?.toString() ?? json['accessType']?.toString() ?? '',
      company: json['organizationName']?.toString() ?? '',
      accessType: json['accessType']?.toString(),
      roleCode: json['roleCode']?.toString(),
      roleId: json['roleId']?.toString(),
      profileId: json['profileId']?.toString(),
    );
  }
}
