class DashboardSessionModel {
  final String classSessionId;
  final String className;
  final String hallName;
  final String teacherName;
  final String startTime;
  final String endTime;
  final String status;
  final int inside;
  final int enrolled;

  const DashboardSessionModel({
    required this.classSessionId,
    required this.className,
    required this.hallName,
    required this.teacherName,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.inside,
    required this.enrolled,
  });

  factory DashboardSessionModel.fromJson(Map<String, dynamic> json) {
    return DashboardSessionModel(
      classSessionId: json['classSessionId']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      hallName: json['hallName']?.toString() ?? '',
      teacherName: json['teacherName']?.toString() ?? '',
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      inside: int.tryParse(json['inside']?.toString() ?? '') ?? 0,
      enrolled: int.tryParse(json['enrolled']?.toString() ?? '') ?? 0,
    );
  }
}
