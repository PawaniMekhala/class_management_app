// import 'package:flutter/foundation.dart';

// import '../core/services/attendance_service.dart';
// import '../models/attendance_model.dart';

// class AttendanceProvider extends ChangeNotifier {
//   final AttendanceService _service = AttendanceService();

//   List<AttendanceRecord> getSessionRecords({
//     required int instituteId,
//     required int classId,
//     required DateTime date,
//     required String startTime,
//   }) {
//     return _service.getRecords(
//       instituteId: instituteId,
//       classId: classId,
//       date: date,
//       startTime: startTime,
//     );
//   }

//   bool isSessionEnded({
//     required int instituteId,
//     required int classId,
//     required DateTime date,
//     required String startTime,
//   }) {
//     return _service.isSessionEnded(
//       instituteId: instituteId,
//       classId: classId,
//       date: date,
//       startTime: startTime,
//     );
//   }

//   AttendanceRecord? getActiveAttendance({
//     required int instituteId,
//     required int studentId,
//   }) {
//     return _service.getActiveAttendance(
//       instituteId: instituteId,
//       studentId: studentId,
//     );
//   }

//   Future<void> checkIn(AttendanceRecord record) async {
//     await _service.checkIn(record);
//     notifyListeners();
//   }

//   Future<void> checkOut(AttendanceRecord record) async {
//     await _service.checkOut(record);
//     notifyListeners();
//   }

//   Future<void> endSession({
//     required int instituteId,
//     required int classId,
//     required DateTime date,
//     required String startTime,
//     required List<int> enrolledStudentIds,
//   }) async {
//     await _service.endSession(
//       instituteId: instituteId,
//       classId: classId,
//       date: date,
//       startTime: startTime,
//       enrolledStudentIds: enrolledStudentIds,
//     );

//     notifyListeners();
//   }
// }

import 'package:flutter/foundation.dart';

import '../core/services/attendance_service.dart';
import '../core/services/attendance_api_service.dart';
import '../models/attendance_model.dart';
import '../models/attendance_api_model.dart';

class AttendanceProvider extends ChangeNotifier {
  // Existing local service (kept temporarily for screen compatibility).
  final AttendanceService _service = AttendanceService();

  // New backend API service.
  final AttendanceApiService _apiService = AttendanceApiService();

  // ==================== EXISTING LOCAL METHODS ====================
  // These remain temporarily so existing screens continue working.

  List<AttendanceRecord> getSessionRecords({
    required int instituteId,
    required int classId,
    required DateTime date,
    required String startTime,
  }) {
    return _service.getRecords(
      instituteId: instituteId,
      classId: classId,
      date: date,
      startTime: startTime,
    );
  }

  bool isSessionEnded({
    required int instituteId,
    required int classId,
    required DateTime date,
    required String startTime,
  }) {
    return _service.isSessionEnded(
      instituteId: instituteId,
      classId: classId,
      date: date,
      startTime: startTime,
    );
  }

  AttendanceRecord? getActiveAttendance({
    required int instituteId,
    required int studentId,
  }) {
    return _service.getActiveAttendance(
      instituteId: instituteId,
      studentId: studentId,
    );
  }

  Future<void> checkIn(AttendanceRecord record) async {
    await _service.checkIn(record);
    notifyListeners();
  }

  Future<void> checkOut(AttendanceRecord record) async {
    await _service.checkOut(record);
    notifyListeners();
  }

  Future<void> endSession({
    required int instituteId,
    required int classId,
    required DateTime date,
    required String startTime,
    required List<int> enrolledStudentIds,
  }) async {
    await _service.endSession(
      instituteId: instituteId,
      classId: classId,
      date: date,
      startTime: startTime,
      enrolledStudentIds: enrolledStudentIds,
    );
    notifyListeners();
  }

  // ==================== NEW API METHODS ====================

  /// Scan a student using QR code, student number, code, NIC or mobile.
  Future<AttendanceScanModel> scanStudent(String qrCode) async {
    return await _apiService.scanStudent(qrCode);
  }

  /// Record a student's entry into a class session.
  Future<AttendanceCheckInModel> apiCheckIn({
    required String qrCode,
    String? studentId,
    required String classSessionId,
    bool allowOverLimit = false,
  }) async {
    final result = await _apiService.checkIn(
      qrCode: qrCode,
      studentId: studentId,
      classSessionId: classSessionId,
      allowOverLimit: allowOverLimit,
    );

    notifyListeners();
    return result;
  }

  /// Record a student's exit from the institute/class.
  Future<AttendanceCheckOutModel> apiCheckOut({
    required String qrCode,
    String? studentId,
    required String reason,
    String? remarks,
  }) async {
    final result = await _apiService.checkOut(
      qrCode: qrCode,
      studentId: studentId,
      reason: reason,
      remarks: remarks,
    );

    notifyListeners();
    return result;
  }

  /// Load attendance sessions for a selected date.
  Future<List<AttendanceSessionModel>> loadAttendanceSessions({
    required DateTime date,
  }) async {
    return await _apiService.getSessions(date: date);
  }

  /// Load the roster for a specific backend class session.
  Future<List<AttendanceRosterStudentModel>> loadSessionRoster({
    required String classSessionId,
  }) async {
    return await _apiService.getSessionRoster(classSessionId: classSessionId);
  }

  /// Load students who are currently inside.
  Future<List<dynamic>> loadInsideStudents({String? classSessionId}) async {
    return await _apiService.getInsideStudents(classSessionId: classSessionId);
  }

  /// End a class using its backend session UUID.
  Future<Map<String, dynamic>> endClassBySessionId({
    required String classSessionId,
  }) async {
    final result = await _apiService.endClass(classSessionId: classSessionId);

    notifyListeners();
    return result;
  }
}
