// import 'package:flutter/material.dart';

// import '../core/services/class_detail_service.dart';
// import '../models/class_detail_model.dart';

// class ClassDetailProvider extends ChangeNotifier {
//   final ClassDetailService _service = ClassDetailService();

//   bool isLoading = false;

//   String? error;

//   ClassDetailApiModel? classDetail;

//   Future<void> loadClass(String id) async {
//     debugPrint("========== LOADING CLASS DETAILS ==========");
//     debugPrint("ID: $id");

//     isLoading = true;
//     error = null;

//     notifyListeners();

//     try {
//       classDetail = await _service.getClassById(id);

//       debugPrint("========== CLASS DETAILS LOADED ==========");
//     } catch (e) {
//       error = e.toString();

//       debugPrint("CLASS DETAIL ERROR: $e");
//     }

//     isLoading = false;
//     notifyListeners();
//   }
// }

import 'package:flutter/material.dart';

import '../core/services/class_detail_service.dart';
import '../core/services/enrollment_service.dart';
import '../models/class_detail_model.dart';
import '../models/enrollment_model.dart';

class ClassDetailProvider extends ChangeNotifier {
  final ClassDetailService _service = ClassDetailService();
  final EnrollmentService _enrollmentService = EnrollmentService();

  bool isLoading = false;
  bool isEnrollmentsLoading = false;

  String? error;
  String? enrollmentError;

  ClassDetailApiModel? classDetail;

  List<EnrollmentModel> enrollments = [];

  int get enrolledCount => enrollments
      .where((e) => e.status.trim().toLowerCase() == 'enrolled')
      .length;

  Future<void> loadClass(String id) async {
    debugPrint("========== LOADING CLASS DETAILS ==========");
    debugPrint("ID: $id");

    isLoading = true;
    error = null;

    notifyListeners();

    try {
      classDetail = await _service.getClassById(id);

      debugPrint("========== CLASS DETAILS LOADED ==========");
    } catch (e) {
      error = e.toString();

      debugPrint("CLASS DETAIL ERROR: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadClassEnrollments({
    required int instituteId,
    required String classId,
  }) async {
    isEnrollmentsLoading = true;
    enrollmentError = null;

    notifyListeners();

    try {
      enrollments = await _enrollmentService.getEnrollments(
        instituteId,
        classId: classId,
      );

      debugPrint("CLASS ENROLLMENTS LOADED: ${enrollments.length}");
      debugPrint("CURRENTLY ENROLLED: $enrolledCount");
    } catch (e) {
      enrollmentError = e.toString();

      debugPrint("CLASS ENROLLMENT ERROR: $e");
    }

    isEnrollmentsLoading = false;
    notifyListeners();
  }
}
