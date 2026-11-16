import 'package:flutter/foundation.dart';

import '../core/services/teacher_service.dart';
import '../models/teacher_model.dart';

class TeacherProvider extends ChangeNotifier {
  final TeacherService _service = TeacherService();

  List<TeacherModel> _teachers = [];
  String _searchQuery = '';
  int? _currentInstituteId;

  bool isLoading = false;
  String? errorMessage;

  List<TeacherModel> get allTeachers => List.unmodifiable(_teachers);

  List<TeacherModel> get teachers => List.unmodifiable(_teachers);

  Future<void> searchTeachers(String query) async {
    _searchQuery = query;

    if (_currentInstituteId != null) {
      await loadTeachers(_currentInstituteId!);
    }
  }

  Future<void> loadTeachers(int instituteId, {String? search}) async {
    _currentInstituteId = instituteId;
    _teachers = [];
    _searchQuery = '';
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getTeachers(
        instituteId,
        // search: search
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );

      // Ignore old responses if the admin switched institutes.
      if (_currentInstituteId != instituteId) return;

      _teachers = result;
    } catch (_) {
      if (_currentInstituteId != instituteId) return;

      errorMessage = 'Unable to load teachers.';
    } finally {
      if (_currentInstituteId == instituteId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }
}
