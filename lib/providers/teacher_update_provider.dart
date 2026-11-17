import 'package:flutter/foundation.dart';

import '../core/services/teacher_update_service.dart';

class TeacherUpdateProvider extends ChangeNotifier {
  final TeacherUpdateService _service = TeacherUpdateService();

  bool isLoading = false;

  String? errorMessage;

  Future<bool> updateTeacher(Map<String, dynamic> body) async {
    try {
      isLoading = true;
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
}
