class StudentGuardianInput {
  final String name;
  final String relationship;
  final String mobile;
  final String? whatsAppNo;
  final String? email;
  final String? nic;
  final String? occupation;

  // Retained for compatibility with your current form.
  final bool isPrimary;
  final bool isEmergency;

  const StudentGuardianInput({
    required this.name,
    required this.relationship,
    required this.mobile,
    this.whatsAppNo,
    this.email,
    this.nic,
    this.occupation,
    this.isPrimary = false,
    this.isEmergency = false,
  });

  Map<String, dynamic> toJson() => {
    'fullName': name,
    'relationship': relationship,
    'mobile': mobile,
    'whatsAppNo': whatsAppNo,
    'email': email,
    'nic': nic,
    'occupation': occupation,
  };
}

class StudentRegistrationInput {
  // Retained for compatibility with your existing form.
  // The selected institute is identified by the access token.
  final int instituteId;

  final String fullName;
  final String educationLevel;
  final DateTime dateOfBirth;
  final String gender;

  final String gradeId;
  final String medium;
  final String schoolName;

  final String mobile;
  final String whatsapp;
  final String email;
  final String address;

  final String districtId;
  final String cityId;

  final DateTime admissionDate;
  final double? registrationFee;
  final bool sendLoginSms;
  final List<StudentGuardianInput> guardians;

  // Optional backend fields.
  final String? stream;
  final String? higherCourseType;
  final String? ageGroup;
  final String? bloodGroup;
  final String? allergies;
  final String? medicalConditions;
  final String? specialCareNotes;
  final String? nic;
  final String? postalCode;

  const StudentRegistrationInput({
    required this.instituteId,
    required this.fullName,
    required this.educationLevel,
    required this.dateOfBirth,
    required this.gender,
    required this.gradeId,
    required this.medium,
    required this.schoolName,
    required this.mobile,
    required this.whatsapp,
    required this.email,
    required this.address,
    required this.districtId,
    required this.cityId,
    required this.admissionDate,
    required this.registrationFee,
    required this.sendLoginSms,
    required this.guardians,
    this.stream,
    this.higherCourseType,
    this.ageGroup,
    this.bloodGroup,
    this.allergies,
    this.medicalConditions,
    this.specialCareNotes,
    this.nic,
    this.postalCode,
  });

  String? get educationCategory {
    switch (educationLevel) {
      case 'Early Childhood (Nursery)':
        return 'Nursery';
      case 'Primary (Grade 1–5)':
        return 'Primary';
      case 'Secondary (Grade 6–11)':
        return 'Secondary';
      case 'Advanced Level (Grade 12–13)':
        return 'AdvancedLevel';
      case 'Higher Education (University / College)':
        return 'Higher';
      default:
        return null;
    }
  }

  String? _optionalText(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  Map<String, dynamic> toJson() {
    final category = educationCategory;

    if (category == null) {
      throw ArgumentError('Unsupported education category.');
    }

    return {
      'fullName': fullName,
      'educationCategory': category,
      'dateOfBirth': dateOfBirth.toIso8601String().substring(0, 10),
      'gender': gender,
      'gradeId': gradeId,
      'medium': medium,
      'schoolName': _optionalText(schoolName),
      'stream': _optionalText(stream),
      'higherCourseType': _optionalText(higherCourseType),
      'ageGroup': _optionalText(ageGroup),
      'bloodGroup': _optionalText(bloodGroup),
      'allergies': _optionalText(allergies),
      'medicalConditions': _optionalText(medicalConditions),
      'specialCareNotes': _optionalText(specialCareNotes),
      'mobile': _optionalText(mobile),
      'whatsAppNo': _optionalText(whatsapp),
      'email': _optionalText(email),
      'nic': _optionalText(nic),
      'address': _optionalText(address),
      'postalCode': _optionalText(postalCode),
      'districtId': districtId,
      'cityId': cityId,
      'admissionDate': admissionDate.toIso8601String().substring(0, 10),
      'registrationFee': registrationFee,
      'guardians': guardians.map((g) => g.toJson()).toList(),
      'sendCredentialsBySms': sendLoginSms,
    };
  }
}
