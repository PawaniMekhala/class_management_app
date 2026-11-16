import 'package:flutter/foundation.dart';

import '../core/services/teacher_detail_service.dart';
import '../models/teacher_detail_model.dart';
import '../models/teacher_model.dart';

class TeacherDetailProvider extends ChangeNotifier {
  final TeacherDetailService _service = TeacherDetailService();

  TeacherDetailModel? teacher;
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadTeacher({
    required int instituteId,
    // required int localId,
    // required String studentId,
    required TeacherModel selectedTeacher,
  }) async {
    isLoading = true;
    errorMessage = null;
    teacher = null;
    notifyListeners();

    try {
      debugPrint('========== LOAD TEACHER DETAILS ==========');
      debugPrint('Institute ID: $instituteId');
      debugPrint('Teacher ID: ${selectedTeacher.id}');
      debugPrint('Teacher Name: ${selectedTeacher.name}');

      teacher = await _service.getTeacherDetails(
        instituteId: instituteId,
        // localId: localId,
        teacher: selectedTeacher,
      );

      debugPrint('Teacher loaded successfully');
      debugPrint('Name: ${teacher!.name}');
      debugPrint('Email: ${teacher!.email}');
      debugPrint('=========================================');
    } catch (_) {
      errorMessage = 'Unable to load teacher details.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
