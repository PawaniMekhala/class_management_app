class InstituteBranchModel {
  final String id;
  final String organizationId;
  final String organizationName;
  final String name;
  final String code;
  final String email;
  final String contactNo;
  final String address;
  final String districtId;
  final String districtName;
  final String cityId;
  final String cityName;
  final String status;
  final String createdDate;

  const InstituteBranchModel({
    required this.id,
    required this.organizationId,
    required this.organizationName,
    required this.name,
    required this.code,
    required this.email,
    required this.contactNo,
    required this.address,
    required this.districtId,
    required this.districtName,
    required this.cityId,
    required this.cityName,
    required this.status,
    required this.createdDate,
  });

  // Compatibility getters for existing display code.
  String get city => cityName;
  String get district => districtName;

  factory InstituteBranchModel.fromJson(Map<String, dynamic> json) {
    return InstituteBranchModel(
      id: json['id']?.toString() ?? '',
      organizationId: json['organizationId']?.toString() ?? '',
      organizationName: json['organizationName']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      contactNo: json['contactNo']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      districtId: json['districtId']?.toString() ?? '',
      districtName: json['districtName']?.toString() ?? '',
      cityId: json['cityId']?.toString() ?? '',
      cityName: json['cityName']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      createdDate: json['createdDate']?.toString() ?? '',
    );
  }
}
