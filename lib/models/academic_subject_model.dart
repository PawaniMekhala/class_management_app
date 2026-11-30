class AcademicSubjectModel {
  final String id;
  final String name;
  final String code;
  final String subjectType;
  final String educationCategory;
  final String? masterSubjectId;
  final String? masterSubjectName;
  final String description;
  final int classCount;
  final int courseCount;

  const AcademicSubjectModel({
    required this.id,
    required this.name,
    required this.code,
    required this.subjectType,
    required this.educationCategory,
    this.masterSubjectId,
    this.masterSubjectName,
    required this.description,
    required this.classCount,
    required this.courseCount,
  });

  factory AcademicSubjectModel.fromJson(Map<String, dynamic> json) {
    return AcademicSubjectModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      subjectType: json['subjectType'] ?? '',
      educationCategory: json['educationCategory'] ?? '',
      masterSubjectId: json['masterSubjectId']?.toString(),
      masterSubjectName: json['masterSubjectName'],
      description: json['description'] ?? '',
      classCount: json['classCount'] ?? 0,
      courseCount: json['courseCount'] ?? 0,
    );
  }
}
