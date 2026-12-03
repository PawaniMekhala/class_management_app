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
      teacherId: json['teacherId']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      isPrimary: json['isPrimary'] == true,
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
      id: json['id']?.toString() ?? '',
      dayOfWeek: json['dayOfWeek']?.toString() ?? '',
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
      hallId: json['hallId']?.toString() ?? '',
      hallName: json['hallName']?.toString() ?? '',
      effectiveFrom: json['effectiveFrom']?.toString() ?? '',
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

  final String? paymentPlanId;
  final String paymentPlanName;

  final int maxStudents;
  final int enrolledCount;

  final String startDate;
  final String? endDate;

  final String description;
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
    this.paymentPlanId,
    this.paymentPlanName = '',
    required this.maxStudents,
    required this.enrolledCount,
    required this.startDate,
    this.endDate,
    this.description = '',
    required this.status,
    required this.upcomingSessionCount,
    required this.teachers,
    required this.schedules,
  });

  factory ClassApiModel.fromJson(Map<String, dynamic> json) {
    return ClassApiModel(
      id: json['id']?.toString() ?? '',
      classCode: json['classCode']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      educationCategory: json['educationCategory']?.toString() ?? '',

      gradeId: json['gradeId']?.toString() ?? '',
      gradeName: json['gradeName']?.toString() ?? '',

      subjectId: json['subjectId']?.toString() ?? '',
      subjectName: json['subjectName']?.toString() ?? '',

      paymentPlanId: json['paymentPlanId']?.toString(),
      paymentPlanName: json['paymentPlanName']?.toString() ?? '',

      maxStudents: _toInt(json['maxStudents']),
      enrolledCount: _toInt(json['enrolledCount']),

      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString(),

      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      upcomingSessionCount: _toInt(json['upcomingSessionCount']),

      teachers: (json['teachers'] as List? ?? [])
          .whereType<Map>()
          .map((e) => ApiClassTeacher.fromJson(Map<String, dynamic>.from(e)))
          .toList(),

      schedules: (json['schedules'] as List? ?? [])
          .whereType<Map>()
          .map((e) => ApiClassSchedule.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
