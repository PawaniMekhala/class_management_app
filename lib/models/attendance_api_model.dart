// import 'package:flutter/foundation.dart';

/// Converts API date values safely.
DateTime? _parseAttendanceDate(dynamic value) {
  if (value == null || value.toString().isEmpty) return null;
  return DateTime.tryParse(value.toString());
}

/// ==================== SCAN STUDENT RESPONSE ====================

class AttendanceScanModel {
  final bool valid;
  final bool canEnter;
  final String studentId;
  final String studentNo;
  final String studentCode;
  final String fullName;
  final String status;
  final List<EligibleAttendanceSession> eligibleClasses;
  final List<dynamic> classes;
  final int totalDue;
  final int totalOverdue;

  AttendanceScanModel({
    required this.valid,
    required this.canEnter,
    required this.studentId,
    required this.studentNo,
    required this.studentCode,
    required this.fullName,
    required this.status,
    required this.eligibleClasses,
    required this.classes,
    required this.totalDue,
    required this.totalOverdue,
  });

  factory AttendanceScanModel.fromJson(Map<String, dynamic> json) {
    final eligible = json['eligibleClasses'] as List? ?? [];

    return AttendanceScanModel(
      valid: json['valid'] == true,
      canEnter: json['canEnter'] == true,
      studentId: json['studentId']?.toString() ?? '',
      studentNo: json['studentNo']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      eligibleClasses: eligible
          .whereType<Map<String, dynamic>>()
          .map(EligibleAttendanceSession.fromJson)
          .toList(),
      classes: json['classes'] as List? ?? [],
      totalDue: _toInt(json['totalDue']),
      totalOverdue: _toInt(json['totalOverdue']),
    );
  }
}

/// ==================== ELIGIBLE CLASS SESSION ====================

class EligibleAttendanceSession {
  final String classSessionId;
  final String classId;
  final String classCode;
  final String className;
  final String teacherName;
  final String hallName;
  final DateTime? startTime;
  final DateTime? endTime;
  final bool isRunning;
  final int startsInMinutes;
  final bool alreadyInside;
  final String paymentStatus;
  final String paymentNote;
  final int unpaidEntries;
  final int maxUnpaidEntries;
  final bool graceExceeded;
  final List<dynamic> pendingMaterials;

  EligibleAttendanceSession({
    required this.classSessionId,
    required this.classId,
    required this.classCode,
    required this.className,
    required this.teacherName,
    required this.hallName,
    required this.startTime,
    required this.endTime,
    required this.isRunning,
    required this.startsInMinutes,
    required this.alreadyInside,
    required this.paymentStatus,
    required this.paymentNote,
    required this.unpaidEntries,
    required this.maxUnpaidEntries,
    required this.graceExceeded,
    required this.pendingMaterials,
  });

  factory EligibleAttendanceSession.fromJson(Map<String, dynamic> json) {
    return EligibleAttendanceSession(
      classSessionId: json['classSessionId']?.toString() ?? '',
      classId: json['classId']?.toString() ?? '',
      classCode: json['classCode']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      teacherName: json['teacherName']?.toString() ?? '',
      hallName: json['hallName']?.toString() ?? '',
      startTime: _parseAttendanceDate(json['startTime']),
      endTime: _parseAttendanceDate(json['endTime']),
      isRunning: json['isRunning'] == true,
      startsInMinutes: _toInt(json['startsInMinutes']),
      alreadyInside: json['alreadyInside'] == true,
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      paymentNote: json['paymentNote']?.toString() ?? '',
      unpaidEntries: _toInt(json['unpaidEntries']),
      maxUnpaidEntries: _toInt(json['maxUnpaidEntries']),
      graceExceeded: json['graceExceeded'] == true,
      pendingMaterials: json['pendingMaterials'] as List? ?? [],
    );
  }
}

/// ==================== CHECK-IN RESPONSE ====================

class AttendanceCheckInModel {
  final String attendanceId;
  final String studentName;
  final String className;
  final String hallName;
  final DateTime? checkInTime;
  final bool isLate;
  final String paymentStatus;
  final int unpaidEntries;
  final int maxUnpaidEntries;
  final List<dynamic> warnings;
  final List<dynamic> pendingMaterials;

  AttendanceCheckInModel({
    required this.attendanceId,
    required this.studentName,
    required this.className,
    required this.hallName,
    required this.checkInTime,
    required this.isLate,
    required this.paymentStatus,
    required this.unpaidEntries,
    required this.maxUnpaidEntries,
    required this.warnings,
    required this.pendingMaterials,
  });

  factory AttendanceCheckInModel.fromJson(Map<String, dynamic> json) {
    return AttendanceCheckInModel(
      attendanceId: json['attendanceId']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      hallName: json['hallName']?.toString() ?? '',
      checkInTime: _parseAttendanceDate(json['checkInTime']),
      isLate: json['isLate'] == true,
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      unpaidEntries: _toInt(json['unpaidEntries']),
      maxUnpaidEntries: _toInt(json['maxUnpaidEntries']),
      warnings: json['warnings'] as List? ?? [],
      pendingMaterials: json['pendingMaterials'] as List? ?? [],
    );
  }
}

/// ==================== CHECK-OUT RESPONSE ====================

class AttendanceCheckOutModel {
  final String attendanceId;
  final String studentName;
  final String className;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final int activeMinutes;
  final String reason;

  AttendanceCheckOutModel({
    required this.attendanceId,
    required this.studentName,
    required this.className,
    required this.checkInTime,
    required this.checkOutTime,
    required this.activeMinutes,
    required this.reason,
  });

  factory AttendanceCheckOutModel.fromJson(Map<String, dynamic> json) {
    return AttendanceCheckOutModel(
      attendanceId: json['attendanceId']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      checkInTime: _parseAttendanceDate(json['checkInTime']),
      checkOutTime: _parseAttendanceDate(json['checkOutTime']),
      activeMinutes: _toInt(json['activeMinutes']),
      reason: json['reason']?.toString() ?? '',
    );
  }
}

/// ==================== SESSION MODEL ====================

class AttendanceSessionModel {
  final String classSessionId;
  final String classId;
  final String classCode;
  final String className;
  final String teacherName;
  final String hallName;
  final DateTime? date;
  final DateTime? startTime;
  final DateTime? endTime;
  final String status;
  final int enrolled;
  final int inside;
  final int checkedOut;
  final int completed;
  final int absent;
  final int late;
  final int unpaidEntries;
  final List<dynamic> students;

  AttendanceSessionModel({
    required this.classSessionId,
    required this.classId,
    required this.classCode,
    required this.className,
    required this.teacherName,
    required this.hallName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.enrolled,
    required this.inside,
    required this.checkedOut,
    required this.completed,
    required this.absent,
    required this.late,
    required this.unpaidEntries,
    required this.students,
  });

  factory AttendanceSessionModel.fromJson(Map<String, dynamic> json) {
    return AttendanceSessionModel(
      classSessionId: json['classSessionId']?.toString() ?? '',
      classId: json['classId']?.toString() ?? '',
      classCode: json['classCode']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      teacherName: json['teacherName']?.toString() ?? '',
      hallName: json['hallName']?.toString() ?? '',
      date: _parseAttendanceDate(json['date']),
      startTime: _parseAttendanceDate(json['startTime']),
      endTime: _parseAttendanceDate(json['endTime']),
      status: json['status']?.toString() ?? '',
      enrolled: _toInt(json['enrolled']),
      inside: _toInt(json['inside']),
      checkedOut: _toInt(json['checkedOut']),
      completed: _toInt(json['completed']),
      absent: _toInt(json['absent']),
      late: _toInt(json['late']),
      unpaidEntries: _toInt(json['unpaidEntries']),
      students: json['students'] as List? ?? [],
    );
  }
}

/// ==================== SESSION ROSTER MODEL ====================

class AttendanceRosterStudentModel {
  final String? attendanceId;
  final String studentId;
  final String studentNo;
  final String studentCode;
  final String fullName;
  final String classSessionId;
  final String status;
  final bool isLate;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final int activeMinutes;
  final String paymentStatus;
  final bool corrected;
  final String remarks;

  AttendanceRosterStudentModel({
    required this.attendanceId,
    required this.studentId,
    required this.studentNo,
    required this.studentCode,
    required this.fullName,
    required this.classSessionId,
    required this.status,
    required this.isLate,
    required this.checkInTime,
    required this.checkOutTime,
    required this.activeMinutes,
    required this.paymentStatus,
    required this.corrected,
    required this.remarks,
  });

  factory AttendanceRosterStudentModel.fromJson(Map<String, dynamic> json) {
    return AttendanceRosterStudentModel(
      attendanceId: json['attendanceId']?.toString(),
      studentId: json['studentId']?.toString() ?? '',
      studentNo: json['studentNo']?.toString() ?? '',
      studentCode: json['studentCode']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      classSessionId: json['classSessionId']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Scheduled',
      isLate: json['isLate'] == true,
      checkInTime: _parseAttendanceDate(json['checkInTime']),
      checkOutTime: _parseAttendanceDate(json['checkOutTime']),
      activeMinutes: _toInt(json['activeMinutes']),
      paymentStatus: json['paymentStatus']?.toString() ?? '',
      corrected: json['corrected'] == true,
      remarks: json['remarks']?.toString() ?? '',
    );
  }
}

/// ==================== ATTENDANCE HISTORY SUMMARY ====================

class AttendanceHistoryModel {
  final int total;
  final int attended;
  final int absent;
  final int late;
  final double percentage;
  final List<dynamic> records;

  AttendanceHistoryModel({
    required this.total,
    required this.attended,
    required this.absent,
    required this.late,
    required this.percentage,
    required this.records,
  });

  factory AttendanceHistoryModel.fromJson(Map<String, dynamic> json) {
    return AttendanceHistoryModel(
      total: _toInt(json['total']),
      attended: _toInt(json['attended']),
      absent: _toInt(json['absent']),
      late: _toInt(json['late']),
      percentage: _toDouble(json['percentage']),
      records: json['records'] as List? ?? [],
    );
  }
}

/// ==================== COMMON HELPERS ====================

int _toInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
