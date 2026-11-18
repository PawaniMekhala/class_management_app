class TeacherRegistrationModel {
  final int instituteId;
  final String fullName;
  final String nic;
  final String mobile;
  final bool publishMobile;
  final String email;
  final String qualifications;
  final String bio;
  final String address;
  final String? profileImagePath;

  final String districtId;
  final String cityId;

  final String postalCode;
  final bool publishAddress;

  final List<String> masterSubjectIds;

  final bool sendCredentialsBySms;

  // final String? photoPath;

  const TeacherRegistrationModel({
    required this.instituteId,
    required this.fullName,
    required this.nic,
    required this.mobile,
    required this.publishMobile,
    required this.email,
    required this.qualifications,
    required this.bio,
    required this.address,
    required this.districtId,
    required this.cityId,
    required this.postalCode,
    required this.publishAddress,
    required this.masterSubjectIds,
    required this.sendCredentialsBySms,
    this.profileImagePath,
    // this.photoPath,
  });

  Map<String, dynamic> toJson() {
    return {
      "instituteId": instituteId,
      "fullName": fullName,
      "nic": nic,
      "mobile": mobile,
      "publishMobile": publishMobile,
      "email": email,
      "qualifications": qualifications,
      "bio": bio,
      "address": address,
      "districtId": districtId,
      "cityId": cityId,
      "postalCode": postalCode,
      "publishAddress": publishAddress,
      "masterSubjectIds": masterSubjectIds,
      "sendCredentialsBySms": sendCredentialsBySms,
      "profileImagePath": profileImagePath,
    };
  }
}
