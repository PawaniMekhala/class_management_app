import 'package:flutter/foundation.dart';

import '../core/services/academic_course_service.dart';
import '../models/academic_course_api_model.dart';

class AcademicCourseProvider extends ChangeNotifier {
  final AcademicCourseService _service = AcademicCourseService();

  List<AcademicCourseApiModel> _courses = [];
  String _searchQuery = '';
  int? _currentInstituteId;

  bool isLoading = false;
  String? errorMessage;

  List<AcademicCourseApiModel> get courses {
    final query = _searchQuery.trim().toLowerCase();

    return _courses.where((course) {
      return course.name.toLowerCase().contains(query) ||
          course.courseType.toLowerCase().contains(query) ||
          course.code.toLowerCase().contains(query);
    }).toList();
  }

  void searchCourses(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadCourses(int instituteId) async {
    _currentInstituteId = instituteId;
    _courses = [];
    _searchQuery = '';
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getCourses();

      if (_currentInstituteId != instituteId) return;

      _courses = result;
    } catch (e) {
      if (_currentInstituteId != instituteId) return;
      errorMessage = 'Unable to load courses: $e';
    } finally {
      if (_currentInstituteId == instituteId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> saveCourse(AcademicCourseApiModel course) async {
    await _service.saveCourse(course);

    if (_currentInstituteId != null) {
      await loadCourses(_currentInstituteId!);
    }
  }

  Future<void> deleteCourse(int instituteId, String courseId) async {
    await _service.deleteCourse(courseId);
    await loadCourses(instituteId);
  }
}
