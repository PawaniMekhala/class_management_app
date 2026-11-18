import 'package:flutter/foundation.dart';

import '../models/teacher_detail_model.dart';
import '../core/services/teacher_update_service.dart';

class TeacherUpdateProvider extends ChangeNotifier {
  final TeacherUpdateService _service = TeacherUpdateService();

  bool isLoading = false;
  String? errorMessage;

  Future<bool> updateTeacher(Map<String, dynamic> body) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _service.updateTeacher(body);

      return true;
    } catch (e) {
      errorMessage = e.toString();

      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<TeacherDetailModel?> getTeacherById({
    required String teacherId,
    required int instituteId,
    required int localId,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      final teacher = await _service.getTeacherById(
        teacherId: teacherId,
        instituteId: instituteId,
        localId: localId,
      );

      return teacher;
    } catch (e) {
      errorMessage = e.toString();
      return null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
