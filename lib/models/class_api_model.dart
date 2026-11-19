class ApiClassTeacher {
  final String teacherId;
  final String fullName;
  final bool isPrimary;

  const ApiClassTeacher({
    required this.teacherId,
    required this.fullName,
    required this.isPrimary,
  });

  factory ApiClassTeacher.fromJson(Map<String, dynamic> json) {
    return ApiClassTeacher(
      teacherId: json['teacherId'] ?? '',
      fullName: json['fullName'] ?? '',
      isPrimary: json['isPrimary'] ?? false,
    );
  }
}

class ApiClassSchedule {
  final String id;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String hallId;
  final String hallName;
  final String effectiveFrom;

  const ApiClassSchedule({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.hallId,
    required this.hallName,
    required this.effectiveFrom,
  });

  factory ApiClassSchedule.fromJson(Map<String, dynamic> json) {
    return ApiClassSchedule(
      id: json['id'] ?? '',
      dayOfWeek: json['dayOfWeek'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      hallId: json['hallId'] ?? '',
      hallName: json['hallName'] ?? '',
      effectiveFrom: json['effectiveFrom'] ?? '',
    );
  }
}

class ClassApiModel {
  final String id;
  final String classCode;
  final String name;
  final String educationCategory;
  final String gradeId;
  final String gradeName;
  final String subjectId;
  final String subjectName;
  final int maxStudents;
  final int enrolledCount;
  final String startDate;
  final String status;
  final int upcomingSessionCount;

  final List<ApiClassTeacher> teachers;
  final List<ApiClassSchedule> schedules;

  const ClassApiModel({
    required this.id,
    required this.classCode,
    required this.name,
    required this.educationCategory,
    required this.gradeId,
    required this.gradeName,
    required this.subjectId,
    required this.subjectName,
    required this.maxStudents,
    required this.enrolledCount,
    required this.startDate,
    required this.status,
    required this.upcomingSessionCount,
    required this.teachers,
    required this.schedules,
  });

  factory ClassApiModel.fromJson(Map<String, dynamic> json) {
    return ClassApiModel(
      id: json['id'] ?? '',
      classCode: json['classCode'] ?? '',
      name: json['name'] ?? '',
      educationCategory: json['educationCategory'] ?? '',
      gradeId: json['gradeId'] ?? '',
      gradeName: json['gradeName'] ?? '',
      subjectId: json['subjectId'] ?? '',
      subjectName: json['subjectName'] ?? '',
      maxStudents: json['maxStudents'] ?? 0,
      enrolledCount: json['enrolledCount'] ?? 0,
      startDate: json['startDate'] ?? '',
      status: json['status'] ?? '',
      upcomingSessionCount: json['upcomingSessionCount'] ?? 0,
      teachers: (json['teachers'] as List? ?? [])
          .map((e) => ApiClassTeacher.fromJson(e))
          .toList(),
      schedules: (json['schedules'] as List? ?? [])
          .map((e) => ApiClassSchedule.fromJson(e))
          .toList(),
    );
  }
}
