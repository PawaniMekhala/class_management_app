class AcademicCourseApiModel {
  final String id;
  final String name;
  final String code;
  final String courseType;
  final String description;
  final int durationMonths;
  final int classCount;
  final String? paymentPlanId;
  final List<String> moduleIds;
  final List<CourseModuleModel> modules;

  const AcademicCourseApiModel({
    this.id = '',
    required this.name,
    required this.code,
    required this.courseType,
    required this.description,
    required this.durationMonths,
    this.classCount = 0,
    this.paymentPlanId,
    this.moduleIds = const [],
    this.modules = const [],
  });

  factory AcademicCourseApiModel.fromJson(Map<String, dynamic> json) {
    final moduleList = json['modules'] as List<dynamic>? ?? [];

    return AcademicCourseApiModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      courseType: json['courseType'] as String? ?? '',
      description: json['description'] as String? ?? '',
      durationMonths: (json['durationMonths'] as num?)?.toInt() ?? 0,
      classCount: (json['classCount'] as num?)?.toInt() ?? 0,
      paymentPlanId: json['paymentPlanId']?.toString(),
      modules: moduleList
          .map(
            (module) =>
                CourseModuleModel.fromJson(module as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'code': code,
      'courseType': courseType,
      'description': description,
      'durationMonths': durationMonths,
      'paymentPlanId': paymentPlanId,
      'moduleIds': moduleIds,
    };
  }
}

class CourseModuleModel {
  final String subjectId;
  final String name;
  final String code;
  final int sortOrder;

  const CourseModuleModel({
    required this.subjectId,
    required this.name,
    required this.code,
    required this.sortOrder,
  });

  factory CourseModuleModel.fromJson(Map<String, dynamic> json) {
    return CourseModuleModel(
      subjectId: json['subjectId']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      code: json['code'] as String? ?? '',
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
    );
  }
}
