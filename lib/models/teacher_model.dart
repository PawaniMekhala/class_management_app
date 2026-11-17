class TeacherModel {
  final int id;
  final int instituteId;
  final String name;
  final String teacherCode;
  final String? nic;
  final String? mobile;
  final String? photoUrl;
  final List<String> subjects;
  final int instituteCount;
  final String teacherId;
  final String? profileImagePath;

  const TeacherModel({
    required this.teacherId,
    required this.id,
    required this.instituteId,
    required this.name,
    required this.teacherCode,
    required this.subjects,
    this.nic,
    this.mobile,
    this.photoUrl,
    this.profileImagePath,
    this.instituteCount = 1,
  });

  // factory TeacherModel.fromJson(Map<String, dynamic> json) {
  //   return TeacherModel(
  //     id: (json['id'] as num).toInt(),
  //     instituteId: (json['institute_id'] as num).toInt(),
  //     name: json['name'] as String,
  //     teacherCode: json['teacher_code'] as String,
  //     nic: json['nic'] as String?,
  //     mobile: json['mobile'] as String?,
  //     photoUrl: json['photo_url'] as String?,
  //     subjects: (json['subjects'] as List<dynamic>? ?? [])
  //         .map((subject) => subject.toString())
  //         .toList(),
  //     instituteCount: (json['institute_count'] as num?)?.toInt() ?? 1,
  //   );
  // }

  factory TeacherModel.fromApiJson(
    Map<String, dynamic> json, {
    required int localId,
    required int localInstituteId,
  }) {
    return TeacherModel(
      id: localId,
      instituteId: localInstituteId,
      teacherId: json['teacherId'] ?? '',
      name: json['fullName'] ?? '',
      teacherCode: json['teacherCode'] ?? '',
      nic: json['nic'],
      mobile: json['mobile'],
      photoUrl: null,
      // profileImagePath: json['profileImagePath'] as String?,
      profileImagePath: json['profileImagePath'],
      instituteCount: json['instituteCount'] ?? 1,
      subjects: (json['subjects'] as List? ?? [])
          .map((e) => e['name'].toString())
          .toList(),
    );
  }
}
