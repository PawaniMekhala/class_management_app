class MasterSubjectModel {
  final String id;
  final String name;
  final String educationCategory;

  const MasterSubjectModel({
    required this.id,
    required this.name,
    required this.educationCategory,
  });

  factory MasterSubjectModel.fromJson(Map<String, dynamic> json) {
    return MasterSubjectModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      educationCategory: json['educationCategory']?.toString() ?? '',
    );
  }
}
