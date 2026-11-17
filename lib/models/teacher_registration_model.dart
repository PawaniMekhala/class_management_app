// class TeacherRegistrationModel {
//   final int instituteId;
//   final String fullName;
//   final String nic;
//   final String mobile;
//   final String email;

//   final String qualifications;
//   final String bio;

//   final String address;
//   final String postalCode;

//   final String districtId;
//   final String cityId;

//   final bool publishMobile;
//   final bool publishAddress;

//   final List<String> masterSubjectIds;

//   final bool sendCredentialsBySms;
//   final bool sendLoginSms;
//   final String? photoPath;

//   final String district;
//   final String city;

//   const TeacherRegistrationModel({
//     required this.instituteId,
//     required this.fullName,
//     required this.nic,
//     required this.mobile,
//     required this.publishMobile,
//     required this.email,
//     required this.qualifications,
//     required this.bio,
//     required this.address,
//     required this.district,
//     required this.city,
//     required this.postalCode,
//     required this.publishAddress,
//     required this.masterSubjectIds,
//     required this.sendLoginSms,
//     this.photoPath,
//     required this.districtId,
//     required this.cityId,
//     required this.sendCredentialsBySms,
//   });

//   Map<String, dynamic> toJson() {
//     return {
//       'institute_id': instituteId,
//       'full_name': fullName,
//       'nic': nic,
//       'mobile': mobile,
//       'publish_mobile': publishMobile,
//       'email': email,
//       'qualifications': qualifications,
//       'bio': bio,
//       'address': address,
//       'district': district,
//       'city': city,
//       "districtId": districtId,
//       "cityId": cityId,

//       'postal_code': postalCode,
//       'publish_address': publishAddress,
//       'subjects': masterSubjectIds,
//       'send_login_sms': sendLoginSms,
//       "sendCredentialsBySms": sendCredentialsBySms,
//     };
//   }
// }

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

  final String districtId;
  final String cityId;

  final String postalCode;
  final bool publishAddress;

  final List<String> masterSubjectIds;

  final bool sendCredentialsBySms;

  final String? photoPath;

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
    this.photoPath,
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
    };
  }
}
