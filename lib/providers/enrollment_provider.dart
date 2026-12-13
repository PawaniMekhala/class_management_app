import 'package:flutter/foundation.dart';

import '../core/services/enrollment_service.dart';
import '../models/enrollment_model.dart';

class EnrollmentProvider extends ChangeNotifier {
  final EnrollmentService _service = EnrollmentService();

  List<EnrollmentModel> _records = [];
  EnrollmentModel? _selectedEnrollment;

  EnrollmentModel? get selectedEnrollment => _selectedEnrollment;

  List<EnrollmentModel> _studentEnrollments = [];

  List<EnrollmentModel> get studentEnrollments => _studentEnrollments;

  bool isStudentEnrollmentsLoading = false;
  String? studentEnrollmentsError;

  bool isDetailsLoading = false;
  String? detailsError;

  String _query = '';
  String _status = 'Enrolled';
  int? _instituteId;

  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;

  String get selectedStatus => _status;

  List<EnrollmentModel> get enrollments {
    final query = _query.trim().toLowerCase();

    return _records.where((record) {
      final matchesStatus =
          record.status.toLowerCase() == _status.toLowerCase();

      final matchesSearch =
          record.studentName.toLowerCase().contains(query) ||
          record.studentCode.toLowerCase().contains(query) ||
          record.studentNo.toLowerCase().contains(query) ||
          record.className.toLowerCase().contains(query) ||
          record.classCode.toLowerCase().contains(query) ||
          record.subjectName.toLowerCase().contains(query) ||
          (record.studentMobile?.toLowerCase().contains(query) ?? false);

      return matchesStatus && matchesSearch;
    }).toList();
  }

  EnrollmentModel? getById(String id) {
    for (final record in _records) {
      if (record.id == id) return record;
    }
    return null;
  }

  void setStatus(String value) {
    _status = value;
    notifyListeners();
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> load(int instituteId) async {
    _instituteId = instituteId;
    _records = [];
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getEnrollments(instituteId);

      if (_instituteId != instituteId) return;

      _records = result;
    } catch (e) {
      if (_instituteId == instituteId) {
        errorMessage = 'Unable to load enrollments.';
        debugPrint('Load enrollments error: $e');
      }
    } finally {
      if (_instituteId == instituteId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadStudentEnrollments({
    required int instituteId,
    required String studentId,
  }) async {
    isStudentEnrollmentsLoading = true;
    studentEnrollmentsError = null;
    _studentEnrollments = [];

    notifyListeners();

    try {
      final result = await _service.getEnrollments(
        instituteId,
        studentId: studentId,
      );

      _studentEnrollments = result;
    } catch (e) {
      studentEnrollmentsError = 'Unable to load student enrollments.';
      debugPrint('Load student enrollments error: $e');
    } finally {
      isStudentEnrollmentsLoading = false;
      notifyListeners();
    }
  }

  Future<void> enroll({
    required String studentId,
    required String classId,
    required String paymentPlanId,
    String? discountId,
    bool acceptWarnings = true,
  }) async {
    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.enroll(
        studentId: studentId,
        classId: classId,
        paymentPlanId: paymentPlanId,
        discountId: discountId,
        acceptWarnings: acceptWarnings,
      );

      if (_instituteId != null) {
        _records = await _service.getEnrollments(_instituteId!);
        _status = 'Enrolled';
        _query = '';
      }
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<void> changePlan({
    required String enrollmentId,
    required String paymentPlanId,
    String? discountId,
  }) async {
    await _service.changePlan(
      enrollmentId: enrollmentId,
      paymentPlanId: paymentPlanId,
      discountId: discountId,
    );

    await _refreshRecords();
  }

  Future<void> changeStatus(
    EnrollmentModel record,
    String status, {
    String? reason,
  }) async {
    final updated = await _service.updateStatus(
      record.id,
      status,
      reason: reason,
    );

    // Update the enrollment list.
    final index = _records.indexWhere((r) => r.id == updated.id);

    if (index != -1) {
      _records[index] = updated;
    }

    // Update the currently opened enrollment details.
    if (_selectedEnrollment?.id == updated.id) {
      _selectedEnrollment = updated;
    }

    // Update student enrollment records if present.
    final studentIndex = _studentEnrollments.indexWhere(
      (r) => r.id == updated.id,
    );

    if (studentIndex != -1) {
      _studentEnrollments[studentIndex] = updated;
    }

    notifyListeners();
  }

  Future<void> _refreshRecords() async {
    if (_instituteId == null) return;

    _records = await _service.getEnrollments(_instituteId!);
    notifyListeners();
  }

  Future<Map<String, dynamic>> checkEnrollment({
    required String studentId,
    required String classId,
  }) {
    return _service.checkEnrollment(studentId: studentId, classId: classId);
  }

  Future<void> loadEnrollmentDetails(String enrollmentId) async {
    isDetailsLoading = true;
    detailsError = null;
    _selectedEnrollment = null;

    notifyListeners();

    try {
      final result = await _service.getEnrollmentById(enrollmentId);

      _selectedEnrollment = result;
    } catch (e) {
      detailsError = 'Unable to load enrollment details.';
      debugPrint('Load enrollment details error: $e');
    } finally {
      isDetailsLoading = false;
      notifyListeners();
    }
  }
}
