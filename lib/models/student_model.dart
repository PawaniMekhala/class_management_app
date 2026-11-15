import 'package:intl/intl.dart';

class StudentModel {
  // Existing fields used by your UI.
  final int id;
  final int instituteId;
  final String name;
  final String studentCode;
  final String grade;
  final String? mobile;
  final DateTime admittedAt;
  final String? photoUrl;
  final int instituteCount;
  final String? nic;
  final String? qrCode;

  // Backend identifiers and additional data.
  final String? studentId;
  final String? instituteStudentId;
  final String? accountId;
  final String? studentNo;
  final String? username;
  final String? gender;
  final String? educationCategory;
  final String? gradeId;
  final String? medium;
  final String? status;
  final bool canEditProfile;

  const StudentModel({
    required this.id,
    required this.instituteId,
    required this.name,
    required this.studentCode,
    required this.grade,
    required this.admittedAt,
    this.mobile,
    this.photoUrl,
    this.instituteCount = 1,
    this.nic,
    this.qrCode,
    this.studentId,
    this.instituteStudentId,
    this.accountId,
    this.studentNo,
    this.username,
    this.gender,
    this.educationCategory,
    this.gradeId,
    this.medium,
    this.status,
    this.canEditProfile = false,
  });

  factory StudentModel.fromApiJson(
    Map<String, dynamic> json, {
    required int localId,
    required int localInstituteId,
  }) {
    final admissionDate = json['admissionDate']?.toString();

    DateTime admittedAt;

    try {
      admittedAt = DateFormat(
        'dd MMM yyyy',
        'en_US',
      ).parseStrict(admissionDate ?? '');
    } catch (_) {
      admittedAt = DateTime(1970);
    }

    return StudentModel(
      id: localId,
      instituteId: localInstituteId,
      name: json['fullName']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      grade: json['gradeName']?.toString() ?? '',
      admittedAt: admittedAt,
      mobile: json['mobile']?.toString(),
      // photoUrl: json['photoUrl']?.toString(),
      photoUrl: (json['profileImagePath'] ?? json['photoUrl'])?.toString(),
      instituteCount: (json['instituteCount'] as num?)?.toInt() ?? 1,
      nic: json['nic']?.toString(),
      qrCode: json['qrCode']?.toString(),
      studentId: json['studentId']?.toString(),
      instituteStudentId: json['instituteStudentId']?.toString(),
      accountId: json['accountId']?.toString(),
      studentNo: json['studentNo']?.toString(),
      username: json['username']?.toString(),
      gender: json['gender']?.toString(),
      educationCategory: json['educationCategory']?.toString(),
      gradeId: json['gradeId']?.toString(),
      medium: json['medium']?.toString(),
      status: json['status']?.toString(),
      canEditProfile: json['canEditProfile'] == true,
    );
  }

  // Keep your existing local-data parser for compatibility.
  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as int,
      instituteId: json['institute_id'] as int,
      name: json['name'] as String,
      studentCode: json['student_code'] as String,
      grade: json['grade'] as String,
      mobile: json['mobile'] as String?,
      admittedAt: DateTime.parse(json['admitted_at'] as String),
      photoUrl: json['photo_url'] as String?,
      instituteCount: (json['institute_count'] as int?) ?? 1,
      nic: json['nic'] as String?,
      qrCode: json['qr_code'] as String?,
    );
  }
}
