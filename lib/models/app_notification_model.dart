// class AppNotificationModel {
//   final int id;
//   final int instituteId;
//   final String title;
//   final String message;
//   final String type;
//   final DateTime createdAt;
//   bool isRead;

//   AppNotificationModel({
//     required this.id,
//     required this.instituteId,
//     required this.title,
//     required this.message,
//     required this.type,
//     required this.createdAt,
//     this.isRead = false,
//   });

//   factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
//     return AppNotificationModel(
//       id: json['id'] as int,
//       instituteId: json['institute_id'] as int,
//       title: json['title'] as String,
//       message: json['message'] as String,
//       type: json['type'] as String,
//       createdAt: DateTime.parse(json['created_at'] as String),
//       isRead: json['is_read'] as bool? ?? false,
//     );
//   }
// }

class AppNotificationModel {
  final String id;
  final String? instituteId;
  final String? instituteName;
  final String title;
  final String message;
  final String type;
  final String? referenceType;
  final String? referenceId;
  final String createdDate;
  final DateTime createdAt;
  bool isRead;

  AppNotificationModel({
    required this.id,
    this.instituteId,
    this.instituteName,
    required this.title,
    required this.message,
    required this.type,
    this.referenceType,
    this.referenceId,
    required this.createdDate,
    required this.createdAt,
    this.isRead = false,
  });

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    return AppNotificationModel(
      id: json['id']?.toString() ?? '',
      instituteId: json['instituteId']?.toString(),
      instituteName: json['instituteName']?.toString(),
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'General',
      referenceType: json['referenceType']?.toString(),
      referenceId: json['referenceId']?.toString(),
      createdDate: json['createdDate']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdTime']?.toString() ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }
}
