class StaffModel {
  // Existing local compatibility fields.
  final int id;
  final int instituteId;

  // Backend identifiers.
  final String apiId;
  final String accountId;
  final String roleId;
  final String roleCode;

  // Staff details.
  final String name;
  final String staffCode;
  final String role;
  final String username;
  final String mobile;
  final String? email;
  final String? nic;
  final String? designation;
  final String status;
  final String joinedDate;

  final bool isActive;

  const StaffModel({
    required this.id,
    required this.instituteId,
    required this.name,
    required this.staffCode,
    required this.role,
    required this.username,
    required this.mobile,
    this.email,
    this.designation,
    this.isActive = true,
    this.apiId = '',
    this.accountId = '',
    this.roleId = '',
    this.roleCode = '',
    this.nic,
    this.status = 'Active',
    this.joinedDate = '',
  });

  factory StaffModel.fromJson(
    Map<String, dynamic> json, {
    int instituteId = 0,
  }) {
    final status = json['status']?.toString() ?? 'Active';

    return StaffModel(
      id: 0,
      instituteId: instituteId,
      apiId: json['id']?.toString() ?? '',
      accountId: json['accountId']?.toString() ?? '',
      name: json['fullName']?.toString() ?? '',
      staffCode: json['staffCode']?.toString() ?? '',
      role: json['roleName']?.toString() ?? '',
      roleId: json['roleId']?.toString() ?? '',
      roleCode: json['roleCode']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      email: json['email']?.toString(),
      nic: json['nic']?.toString(),
      designation: json['designation']?.toString(),
      status: status,
      joinedDate: json['joinedDate']?.toString() ?? '',
      isActive: status.toLowerCase() == 'active',
    );
  }

  StaffModel copyWith({
    String? name,
    String? role,
    String? mobile,
    String? email,
    String? designation,
    String? nic,
    bool? isActive,
    String? status,
    String? roleId,
    String? roleCode,
  }) {
    final updatedStatus =
        status ??
        (isActive == null
            ? this.status
            : isActive
            ? 'Active'
            : 'Disabled');

    return StaffModel(
      id: id,
      instituteId: instituteId,
      name: name ?? this.name,
      staffCode: staffCode,
      role: role ?? this.role,
      username: username,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      designation: designation ?? this.designation,
      nic: nic ?? this.nic,
      isActive: updatedStatus.toLowerCase() == 'active',
      apiId: apiId,
      accountId: accountId,
      roleId: roleId ?? this.roleId,
      roleCode: roleCode ?? this.roleCode,
      status: updatedStatus,
      joinedDate: joinedDate,
    );
  }
}
