// enum ProfileRequestStatus { pending, approved, rejected }

// class ProfileFieldChange {
//   final String fieldName;
//   final String oldValue;
//   final String newValue;

//   const ProfileFieldChange({
//     required this.fieldName,
//     required this.oldValue,
//     required this.newValue,
//   });

//   factory ProfileFieldChange.fromJson(Map<String, dynamic> json) {
//     return ProfileFieldChange(
//       fieldName: json['field_name'] as String,
//       oldValue: json['old_value'] as String? ?? '',
//       newValue: json['new_value'] as String? ?? '',
//     );
//   }
// }

// class StudentProfileRequestModel {
//   final int id;
//   final int studentId;
//   final int instituteId;
//   final String studentName;
//   final String studentCode;
//   final DateTime requestedAt;
//   final List<ProfileFieldChange> changes;

//   ProfileRequestStatus status;
//   DateTime? reviewedAt;

//   StudentProfileRequestModel({
//     required this.id,
//     required this.studentId,
//     required this.instituteId,
//     required this.studentName,
//     required this.studentCode,
//     required this.requestedAt,
//     required this.changes,
//     this.status = ProfileRequestStatus.pending,
//     this.reviewedAt,
//   });

//   factory StudentProfileRequestModel.fromJson(Map<String, dynamic> json) {
//     return StudentProfileRequestModel(
//       id: json['id'] as int,
//       studentId: json['student_id'] as int,
//       instituteId: json['institute_id'] as int,
//       studentName: json['student_name'] as String,
//       studentCode: json['student_code'] as String,
//       requestedAt: DateTime.parse(json['requested_at'] as String),
//       changes: (json['changes'] as List)
//           .map(
//             (item) => ProfileFieldChange.fromJson(item as Map<String, dynamic>),
//           )
//           .toList(),
//       status: ProfileRequestStatus.values.byName(json['status'] as String),
//       reviewedAt: json['reviewed_at'] == null
//           ? null
//           : DateTime.parse(json['reviewed_at'] as String),
//     );
//   }
// }

import 'package:intl/intl.dart';

enum ProfileRequestStatus { pending, approved, rejected }

ProfileRequestStatus _parseStatus(dynamic value) {
  switch (value?.toString().toLowerCase()) {
    case 'approved':
      return ProfileRequestStatus.approved;
    case 'rejected':
      return ProfileRequestStatus.rejected;
    default:
      return ProfileRequestStatus.pending;
  }
}

DateTime _parseRequestDate(dynamic value) {
  if (value == null) return DateTime.now();

  final text = value.toString();

  return DateTime.tryParse(text) ?? DateFormat('dd MMM yyyy', 'en').parse(text);
}

class ProfileFieldChange {
  final String fieldName;
  final String oldValue;
  final String newValue;

  const ProfileFieldChange({
    required this.fieldName,
    required this.oldValue,
    required this.newValue,
  });
}

class StudentProfileRequestModel {
  final String id;
  final String studentId;
  final int instituteId;
  final String studentName;
  final String studentCode;
  final DateTime requestedAt;
  final Map<String, String> current;
  final List<ProfileFieldChange> changes;

  ProfileRequestStatus status;
  String? reviewComment;
  DateTime? reviewedAt;

  StudentProfileRequestModel({
    required this.id,
    required this.studentId,
    this.instituteId = 0,
    required this.studentName,
    required this.studentCode,
    required this.requestedAt,
    required this.current,
    required this.changes,
    this.status = ProfileRequestStatus.pending,
    this.reviewComment,
    this.reviewedAt,
  });

  factory StudentProfileRequestModel.fromJson(
    Map<String, dynamic> json, {
    int instituteId = 0,
  }) {
    final changesJson = Map<String, dynamic>.from(
      json['changes'] as Map? ?? {},
    );

    final currentJson = Map<String, dynamic>.from(
      json['current'] as Map? ?? {},
    );

    final changes = changesJson.entries.map((entry) {
      return ProfileFieldChange(
        fieldName: entry.key,
        oldValue: currentJson[entry.key]?.toString() ?? '',
        newValue: entry.value?.toString() ?? '',
      );
    }).toList();

    return StudentProfileRequestModel(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      instituteId: instituteId,
      studentName: json['studentName']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      requestedAt: _parseRequestDate(json['createdDate']),
      current: currentJson.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      ),
      changes: changes,
      status: _parseStatus(json['status']),
      reviewComment: json['reviewComment']?.toString(),
    );
  }
}
