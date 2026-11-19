import 'class_api_model.dart';

class ClassDetailApiModel extends ClassApiModel {
  const ClassDetailApiModel({
    required super.id,
    required super.classCode,
    required super.name,
    required super.educationCategory,
    required super.gradeId,
    required super.gradeName,
    required super.subjectId,
    required super.subjectName,
    required super.maxStudents,
    required super.enrolledCount,
    required super.startDate,
    required super.status,
    required super.upcomingSessionCount,
    required super.teachers,
    required super.schedules,
  });

  factory ClassDetailApiModel.fromJson(Map<String, dynamic> json) {
    return ClassDetailApiModel(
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
