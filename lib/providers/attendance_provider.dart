import 'package:flutter/foundation.dart';

import '../core/services/attendance_service.dart';
import '../core/services/attendance_api_service.dart';
import '../models/attendance_model.dart';
import '../models/attendance_api_model.dart';

class AttendanceProvider extends ChangeNotifier {
  final AttendanceService _service = AttendanceService();

  final AttendanceApiService _apiService = AttendanceApiService();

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

  Future<AttendanceScanModel> scanStudent(String qrCode) async {
    return await _apiService.scanStudent(qrCode);
  }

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

  Future<List<AttendanceSessionModel>> loadAttendanceSessions({
    required DateTime date,
  }) async {
    return await _apiService.getSessions(date: date);
  }

  Future<List<AttendanceRosterStudentModel>> loadSessionRoster({
    required String classSessionId,
  }) async {
    return await _apiService.getSessionRoster(classSessionId: classSessionId);
  }

  Future<List<dynamic>> loadInsideStudents({String? classSessionId}) async {
    return await _apiService.getInsideStudents(classSessionId: classSessionId);
  }

  Future<Map<String, dynamic>> endClassBySessionId({
    required String classSessionId,
  }) async {
    final result = await _apiService.endClass(classSessionId: classSessionId);

    notifyListeners();
    return result;
  }
}
