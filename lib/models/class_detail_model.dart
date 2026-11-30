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
    super.paymentPlanId,
    super.paymentPlanName = '',
    required super.maxStudents,
    required super.enrolledCount,
    required super.startDate,
    super.endDate,
    super.description = '',
    required super.status,
    required super.upcomingSessionCount,
    required super.teachers,
    required super.schedules,
  });

  factory ClassDetailApiModel.fromJson(Map<String, dynamic> json) {
    final baseClass = ClassApiModel.fromJson(json);

    return ClassDetailApiModel(
      id: baseClass.id,
      classCode: baseClass.classCode,
      name: baseClass.name,
      educationCategory: baseClass.educationCategory,
      gradeId: baseClass.gradeId,
      gradeName: baseClass.gradeName,
      subjectId: baseClass.subjectId,
      subjectName: baseClass.subjectName,
      paymentPlanId: baseClass.paymentPlanId,
      paymentPlanName: baseClass.paymentPlanName,
      maxStudents: baseClass.maxStudents,
      enrolledCount: baseClass.enrolledCount,
      startDate: baseClass.startDate,
      endDate: baseClass.endDate,
      description: baseClass.description,
      status: baseClass.status,
      upcomingSessionCount: baseClass.upcomingSessionCount,
      teachers: baseClass.teachers,
      schedules: baseClass.schedules,
    );
  }
}
