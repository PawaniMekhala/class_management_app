// //  "username": "anjanaj@sltds.lk",
// //   "password": "YourPass123#;123",

// // Method: POST
// // https://mcleapi.dtl.lk/api/IMS/Class/AssignTeacher
// // Authorization: Bearer Token
// // Request Body:

// // Responce Body: 200 OK

// // user name: thig311-sf0002
// // passowrd: Lvf9KNsQKu
// // surjenny6@gmail.com
// //

// // user name: thig311-sf0003
// // tempory passowrd: SVM2MmQjq2
// //Ruwan@thig311-sf0003
// // pawanidanu@gmail.com

// // Username: thig311-sf0002
// // Temporary Password: 57gYEX922S
// D:\flutter projects\Class Management App\class_management_app\lib\models\attendance_scan_model.dart
// import 'eligible_class_model.dart';
// import 'student_class_model.dart';

// class AttendanceScanModel {
//   final bool valid;
//   final bool canEnter;

//   final String studentId;
//   final String studentNo;
//   final String studentCode;
//   final String fullName;
//   final String status;

//   final List<EligibleClassModel> eligibleClasses;

//   final double totalDue;
//   final double overdueAmount;

//   final List<StudentClassModel> classes;

//   AttendanceScanModel({
//     required this.valid,
//     required this.canEnter,
//     required this.studentId,
//     required this.studentNo,
//     required this.studentCode,
//     required this.fullName,
//     required this.status,
//     required this.eligibleClasses,
//     required this.totalDue,
//     required this.overdueAmount,
//     required this.classes,
//   });

//   factory AttendanceScanModel.fromJson(Map<String, dynamic> json) {
//     return AttendanceScanModel(
//       valid: json['valid'] ?? false,
//       canEnter: json['canEnter'] ?? false,

//       studentId: json['studentId'] ?? '',
//       studentNo: json['studentNo'] ?? '',
//       studentCode: json['studentCode'] ?? '',
//       fullName: json['fullName'] ?? '',
//       status: json['status'] ?? '',

//       eligibleClasses: (json['eligibleClasses'] as List<dynamic>? ?? [])
//           .map((item) => EligibleClassModel.fromJson(item))
//           .toList(),

//       totalDue: (json['totalDue'] ?? 0).toDouble(),

//       overdueAmount: (json['overdueAmount'] ?? 0).toDouble(),

//       classes: (json['classes'] as List<dynamic>? ?? [])
//           .map((item) => StudentClassModel.fromJson(item))
//           .toList(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'valid': valid,
//       'canEnter': canEnter,

//       'studentId': studentId,
//       'studentNo': studentNo,
//       'studentCode': studentCode,
//       'fullName': fullName,
//       'status': status,

//       'eligibleClasses': eligibleClasses.map((item) => item.toJson()).toList(),

//       'totalDue': totalDue,
//       'overdueAmount': overdueAmount,

//       'classes': classes.map((item) => item.toJson()).toList(),
//     };
//   }
// }

// D:\flutter projects\Class Management App\class_management_app\lib\models\check_in_response_model.dart
// class CheckInResponseModel {
//   final String attendanceId;

//   final String studentName;
//   final String className;
//   final String hallName;

//   final String checkInTime;

//   final bool isLate;

//   final String paymentStatus;

//   final int unpaidEntries;
//   final int maxUnpaidEntries;

//   final List<String> warnings;

//   final List<String> pendingMaterials;

//   CheckInResponseModel({
//     required this.attendanceId,
//     required this.studentName,
//     required this.className,
//     required this.hallName,
//     required this.checkInTime,
//     required this.isLate,
//     required this.paymentStatus,
//     required this.unpaidEntries,
//     required this.maxUnpaidEntries,
//     required this.warnings,
//     required this.pendingMaterials,
//   });

//   factory CheckInResponseModel.fromJson(Map<String, dynamic> json) {
//     return CheckInResponseModel(
//       attendanceId: json['attendanceId'] ?? '',

//       studentName: json['studentName'] ?? '',
//       className: json['className'] ?? '',
//       hallName: json['hallName'] ?? '',

//       checkInTime: json['checkInTime'] ?? '',

//       isLate: json['isLate'] ?? false,

//       paymentStatus: json['paymentStatus'] ?? '',

//       unpaidEntries: json['unpaidEntries'] ?? 0,
//       maxUnpaidEntries: json['maxUnpaidEntries'] ?? 0,

//       warnings: List<String>.from(json['warnings'] ?? []),

//       pendingMaterials: List<String>.from(json['pendingMaterials'] ?? []),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'attendanceId': attendanceId,

//       'studentName': studentName,
//       'className': className,
//       'hallName': hallName,

//       'checkInTime': checkInTime,

//       'isLate': isLate,

//       'paymentStatus': paymentStatus,

//       'unpaidEntries': unpaidEntries,
//       'maxUnpaidEntries': maxUnpaidEntries,

//       'warnings': warnings,

//       'pendingMaterials': pendingMaterials,
//     };
//   }
// }

// D:\flutter projects\Class Management App\class_management_app\lib\models\check_out_response_model.dart
// class CheckOutResponseModel {
//   final String attendanceId;

//   final String studentName;
//   final String className;

//   final String checkInTime;
//   final String checkOutTime;

//   final int activeMinutes;

//   final String reason;

//   CheckOutResponseModel({
//     required this.attendanceId,
//     required this.studentName,
//     required this.className,
//     required this.checkInTime,
//     required this.checkOutTime,
//     required this.activeMinutes,
//     required this.reason,
//   });

//   factory CheckOutResponseModel.fromJson(Map<String, dynamic> json) {
//     return CheckOutResponseModel(
//       attendanceId: json['attendanceId'] ?? '',

//       studentName: json['studentName'] ?? '',
//       className: json['className'] ?? '',

//       checkInTime: json['checkInTime'] ?? '',
//       checkOutTime: json['checkOutTime'] ?? '',

//       activeMinutes: json['activeMinutes'] ?? 0,

//       reason: json['reason'] ?? '',
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'attendanceId': attendanceId,

//       'studentName': studentName,
//       'className': className,

//       'checkInTime': checkInTime,
//       'checkOutTime': checkOutTime,

//       'activeMinutes': activeMinutes,

//       'reason': reason,
//     };
//   }
// }

// D:\flutter projects\Class Management App\class_management_app\lib\models\eligible_class_model.dart
// class EligibleClassModel {
//   final String classSessionId;
//   final String classId;

//   final String classCode;
//   final String className;
//   final String subjectName;

//   final String teacherName;
//   final String hallName;

//   final String startTime;
//   final String endTime;

//   final bool isRunning;
//   final int startsInMinutes;

//   final bool alreadyInside;

//   final String paymentStatus;
//   final String paymentNote;

//   final int unpaidEntries;
//   final int maxUnpaidEntries;

//   final bool graceExceeded;

//   final List<String> pendingMaterials;

//   EligibleClassModel({
//     required this.classSessionId,
//     required this.classId,
//     required this.classCode,
//     required this.className,
//     required this.subjectName,
//     required this.teacherName,
//     required this.hallName,
//     required this.startTime,
//     required this.endTime,
//     required this.isRunning,
//     required this.startsInMinutes,
//     required this.alreadyInside,
//     required this.paymentStatus,
//     required this.paymentNote,
//     required this.unpaidEntries,
//     required this.maxUnpaidEntries,
//     required this.graceExceeded,
//     required this.pendingMaterials,
//   });

//   factory EligibleClassModel.fromJson(Map<String, dynamic> json) {
//     return EligibleClassModel(
//       classSessionId: json['classSessionId'] ?? '',
//       classId: json['classId'] ?? '',

//       classCode: json['classCode'] ?? '',
//       className: json['className'] ?? '',
//       subjectName: json['subjectName'] ?? '',

//       teacherName: json['teacherName'] ?? '',
//       hallName: json['hallName'] ?? '',

//       startTime: json['startTime'] ?? '',
//       endTime: json['endTime'] ?? '',

//       isRunning: json['isRunning'] ?? false,
//       startsInMinutes: json['startsInMinutes'] ?? 0,

//       alreadyInside: json['alreadyInside'] ?? false,

//       paymentStatus: json['paymentStatus'] ?? '',
//       paymentNote: json['paymentNote'] ?? '',

//       unpaidEntries: json['unpaidEntries'] ?? 0,
//       maxUnpaidEntries: json['maxUnpaidEntries'] ?? 0,

//       graceExceeded: json['graceExceeded'] ?? false,

//       pendingMaterials: List<String>.from(json['pendingMaterials'] ?? []),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'classSessionId': classSessionId,
//       'classId': classId,

//       'classCode': classCode,
//       'className': className,
//       'subjectName': subjectName,

//       'teacherName': teacherName,
//       'hallName': hallName,

//       'startTime': startTime,
//       'endTime': endTime,

//       'isRunning': isRunning,
//       'startsInMinutes': startsInMinutes,

//       'alreadyInside': alreadyInside,

//       'paymentStatus': paymentStatus,
//       'paymentNote': paymentNote,

//       'unpaidEntries': unpaidEntries,
//       'maxUnpaidEntries': maxUnpaidEntries,

//       'graceExceeded': graceExceeded,

//       'pendingMaterials': pendingMaterials,
//     };
//   }
// }

// D:\flutter projects\Class Management App\class_management_app\lib\models\student_class_model.dart
// class StudentClassModel {
//   final String classId;

//   final String classCode;
//   final String className;

//   final String paymentStatus;
//   final String paymentNote;

//   final List<String> pendingTutes;

//   StudentClassModel({
//     required this.classId,
//     required this.classCode,
//     required this.className,
//     required this.paymentStatus,
//     required this.paymentNote,
//     required this.pendingTutes,
//   });

//   factory StudentClassModel.fromJson(Map<String, dynamic> json) {
//     return StudentClassModel(
//       classId: json['classId'] ?? '',

//       classCode: json['classCode'] ?? '',
//       className: json['className'] ?? '',

//       paymentStatus: json['paymentStatus'] ?? '',
//       paymentNote: json['paymentNote'] ?? '',

//       pendingTutes: List<String>.from(json['pendingTutes'] ?? []),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'classId': classId,

//       'classCode': classCode,
//       'className': className,

//       'paymentStatus': paymentStatus,
//       'paymentNote': paymentNote,

//       'pendingTutes': pendingTutes,
//     };
//   }
// }
