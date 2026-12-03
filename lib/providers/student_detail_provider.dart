import 'package:flutter/foundation.dart';

import '../core/services/student_detail_service.dart';
import '../models/student_detail_model.dart';

class StudentDetailProvider extends ChangeNotifier {
  final StudentDetailService _service = StudentDetailService();

  StudentDetailModel? student;
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadStudent({
    required int instituteId,
    required int localId,
    required String studentId,
  }) async {
    isLoading = true;
    errorMessage = null;
    student = null;
    notifyListeners();

    try {
      student = await _service.getStudentDetails(
        instituteId: instituteId,
        localId: localId,
        studentId: studentId,
      );
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
