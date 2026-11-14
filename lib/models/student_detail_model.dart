import 'package:intl/intl.dart';

class StudentDetailModel {
  final int id;
  final int instituteId;
  final String name;
  final String studentCode;
  final String username;
  final String grade;
  final String qrValue;
  // final bool isActive;
  final int instituteCount;
  final String studentUuid;

  final String dateOfBirth;
  final String gender;
  final String school;
  final String mobile;
  final String whatsapp;
  final String address;
  // final String admission;
  final StudentInstituteRegistration instituteRegistration;

  // Additional backend fields needed for Edit Student Profile.
  final String educationCategory;
  final String gradeId;
  final String medium;
  final String email;
  final String postalCode;
  final String districtId;
  final String cityId;
  final String districtName;
  final String cityName;
  final String rawAddress;
  final String? profileImagePath;
  final String? bloodGroup;
  final String? allergies;
  final String? medicalConditions;
  final String? specialCareNotes;
  final bool canEditProfile;

  final List<StudentGuardianModel> guardians;
  final List<StudentEnrolledClassModel> classes;

  const StudentDetailModel({
    required this.id,
    required this.instituteId,
    required this.name,
    required this.studentCode,
    required this.username,
    required this.grade,
    required this.qrValue,
    // required this.isActive,
    required this.instituteCount,
    required this.dateOfBirth,
    required this.gender,
    required this.school,
    required this.mobile,
    required this.whatsapp,
    required this.address,
    // required this.admission,
    required this.guardians,
    required this.classes,
    required this.instituteRegistration,
    required this.studentUuid,

    this.educationCategory = '',
    this.gradeId = '',
    this.medium = '',
    this.email = '',
    this.postalCode = '',
    this.districtId = '',
    this.cityId = '',
    this.districtName = '',
    this.cityName = '',
    this.rawAddress = '',
    this.profileImagePath,
    this.bloodGroup,
    this.allergies,
    this.medicalConditions,
    this.specialCareNotes,
    this.canEditProfile = false,
  });

  factory StudentDetailModel.fromApiJson(
    Map<String, dynamic> json, {
    required int localId,
    required int instituteId,
  }) {
    final admissionText = json['admissionDate']?.toString() ?? '';

    DateTime admissionDate;
    try {
      admissionDate = DateFormat(
        'dd MMM yyyy',
        'en_US',
      ).parseStrict(admissionText);
    } catch (_) {
      admissionDate = DateTime(1970);
    }

    final guardianData = json['guardians'];

    return StudentDetailModel(
      studentUuid: json['studentId']?.toString() ?? '',
      id: localId,
      instituteId: instituteId,
      name: json['fullName']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      grade: json['gradeName']?.toString() ?? '',
      qrValue: json['qrCode']?.toString() ?? '',
      instituteCount: (json['instituteCount'] as num?)?.toInt() ?? 1,
      dateOfBirth: json['dateOfBirth']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      school: json['schoolName']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      whatsapp: json['whatsAppNo']?.toString() ?? '',
      address: [
        json['address']?.toString() ?? '',
        json['cityName']?.toString() ?? '',
        json['districtName']?.toString() ?? '',
      ].where((value) => value.isNotEmpty).join('\n'),
      guardians: guardianData is List
          ? guardianData
                .whereType<Map<String, dynamic>>()
                .map(
                  (item) => StudentGuardianModel(
                    name: item['fullName']?.toString() ?? '',
                    relationship: item['relationship']?.toString() ?? '',
                    mobile: item['mobile']?.toString() ?? '',
                    isPrimary: item['isPrimaryContact'] == true,
                    isEmergency: item['isEmergencyContact'] == true,
                    guardianId: item['guardianId']?.toString() ?? '',
                    whatsapp: item['whatsAppNo']?.toString() ?? '',
                    email: item['email']?.toString() ?? '',
                    nic: item['nic']?.toString() ?? '',
                    occupation: item['occupation']?.toString() ?? '',
                    isPickupAuthorized: item['isPickupAuthorized'] == true,
                  ),
                )
                .toList()
          : [],
      classes: const [],
      instituteRegistration: StudentInstituteRegistration(
        instituteId: instituteId,
        grade: json['gradeName']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        admissionDate: admissionDate,
        registrationFeePaid: (json['registrationFee'] as num?)?.toDouble() ?? 0,
        currency: 'LKR',
      ),

      educationCategory: json['educationCategory']?.toString() ?? '',
      gradeId: json['gradeId']?.toString() ?? '',
      medium: json['medium']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      postalCode: json['postalCode']?.toString() ?? '',
      districtId: json['districtId']?.toString() ?? '',
      cityId: json['cityId']?.toString() ?? '',
      districtName: json['districtName']?.toString() ?? '',
      cityName: json['cityName']?.toString() ?? '',
      rawAddress: json['address']?.toString() ?? '',
      profileImagePath: json['profileImagePath']?.toString(),
      bloodGroup: json['bloodGroup']?.toString(),
      allergies: json['allergies']?.toString(),
      medicalConditions: json['medicalConditions']?.toString(),
      specialCareNotes: json['specialCareNotes']?.toString(),
      canEditProfile: json['canEditProfile'] == true,
    );
  }
}

class StudentGuardianModel {
  final String name;
  final String relationship;
  final String mobile;
  final bool isPrimary;
  final bool isEmergency;

  final String guardianId;
  final String whatsapp;
  final String email;
  final String nic;
  final String occupation;
  final bool isPickupAuthorized;

  const StudentGuardianModel({
    required this.name,
    required this.relationship,
    required this.mobile,
    required this.isPrimary,
    required this.isEmergency,

    this.guardianId = '',
    this.whatsapp = '',
    this.email = '',
    this.nic = '',
    this.occupation = '',
    this.isPickupAuthorized = false,
  });

  factory StudentGuardianModel.fromJson(Map<String, dynamic> json) {
    return StudentGuardianModel(
      name: json['name'] as String,
      relationship: json['relationship'] as String,
      mobile: json['mobile'] as String,
      isPrimary: json['is_primary'] as bool,
      isEmergency: json['is_emergency'] as bool,
    );
  }
}

class StudentEnrolledClassModel {
  final int id;
  final String name;
  final String code;
  final String paymentType;
  final bool isActive;

  const StudentEnrolledClassModel({
    required this.id,
    required this.name,
    required this.code,
    required this.paymentType,
    required this.isActive,
  });

  factory StudentEnrolledClassModel.fromJson(Map<String, dynamic> json) {
    return StudentEnrolledClassModel(
      id: json['id'] as int,
      name: json['name'] as String,
      code: json['code'] as String,
      paymentType: json['payment_type'] as String,
      isActive: json['is_active'] as bool,
    );
  }
}

class StudentInstituteRegistration {
  final int instituteId;
  final String grade;
  final String status;
  final DateTime admissionDate;
  final double registrationFeePaid;
  final String currency;

  const StudentInstituteRegistration({
    required this.instituteId,
    required this.grade,
    required this.status,
    required this.admissionDate,
    required this.registrationFeePaid,
    required this.currency,
  });

  bool get isActive => status.toLowerCase() == 'active';

  factory StudentInstituteRegistration.fromJson(Map<String, dynamic> json) {
    return StudentInstituteRegistration(
      instituteId: json['institute_id'] as int,
      grade: json['grade'] as String,
      status: json['status'] as String,
      admissionDate: DateTime.parse(json['admission_date'] as String),
      registrationFeePaid: (json['registration_fee_paid'] as num).toDouble(),
      currency: json['currency'] as String,
    );
  }
}
