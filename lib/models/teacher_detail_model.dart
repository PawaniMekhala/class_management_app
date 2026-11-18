import 'master_subject_model.dart';

class TeacherDetailModel {
  final int id;
  final int instituteId;
  final String name;
  final String teacherId;
  final String teacherCode;
  final String? nic;
  final String? mobile;
  final bool publishMobile;
  final String? email;
  final String? qualifications;
  final String? about;
  final String? address;
  final String? photoUrl;
  final String? profileImagePath;
  final int instituteCount;
  final List<MasterSubjectModel> subjects;

  bool publishAddress;

  String status;
  String joinedDate;

  final String postalCode;
  final String districtId;
  final String cityId;
  final String districtName;
  final String cityName;
  final String teacherNo;

  TeacherDetailModel({
    required this.id,
    required this.instituteId,
    required this.name,
    required this.teacherId,
    required this.teacherCode,
    required this.publishMobile,
    required this.instituteCount,
    required this.subjects,
    required this.publishAddress,
    required this.status,
    required this.joinedDate,
    this.nic,
    this.mobile,
    this.email,
    this.qualifications,
    this.about,
    this.address,
    this.photoUrl,
    this.profileImagePath,

    this.postalCode = '',
    this.districtId = '',
    this.cityId = '',
    this.districtName = '',
    this.cityName = '',
    required this.teacherNo,
  });

  bool get isSharedProfile => instituteCount > 1;

  factory TeacherDetailModel.fromApiJson(
    Map<String, dynamic> json, {
    required int localId,
    required int localInstituteId,
  }) {
    return TeacherDetailModel(
      id: localId,
      instituteId: localInstituteId,
      name: json['fullName'] ?? '',
      teacherId: json['teacherId'] ?? '',
      teacherNo: json['teacherNo'] ?? '',
      teacherCode: json['teacherCode'] ?? '',
      nic: json['nic'],
      mobile: json['mobile'],
      publishMobile: json['publishMobile'] ?? false,
      email: json['email'],
      qualifications: json['qualifications'],
      about: json['bio'],
      postalCode: json['postalCode']?.toString() ?? '',
      districtId: json['districtId']?.toString() ?? '',
      cityId: json['cityId']?.toString() ?? '',
      districtName: json['districtName']?.toString() ?? '',
      cityName: json['cityName']?.toString() ?? '',
      address: json['address'],
      publishAddress: json['publishAddress'] ?? false,
      status: json['status'] ?? '',
      joinedDate: json['joinedDate'] ?? '',
      photoUrl: null,
      profileImagePath: json['profileImagePath'],
      instituteCount: json['instituteCount'] ?? 1,
      subjects: (json['subjects'] as List? ?? [])
          .map(
            (e) => MasterSubjectModel(
              id: e['id']?.toString() ?? '',
              name: e['name']?.toString() ?? '',
              educationCategory: e['educationCategory']?.toString() ?? '',
            ),
          )
          .toList(),
    );
  }
}
