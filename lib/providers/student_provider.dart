import 'package:flutter/material.dart';

import 'dart:async';

import '../core/services/student_service.dart';
import '../models/student_model.dart';

class StudentProvider extends ChangeNotifier {
  final StudentService _service = StudentService();

  List<StudentModel> _students = [];
  String _searchQuery = '';

  Timer? _searchDebounce;
  int _requestVersion = 0;

  bool isLoading = false;
  String? errorMessage;

  int? _currentInstituteId;

  // List<StudentModel> get students {
  //   final query = _searchQuery.trim().toLowerCase();

  //   return _students.where((student) {
  //     return student.name.toLowerCase().contains(query) ||
  //         student.studentCode.toLowerCase().contains(query) ||
  //         student.grade.toLowerCase().contains(query) ||
  //         (student.mobile?.contains(query) ?? false) ||
  //         (student.nic?.toLowerCase().contains(query) ?? false) ||
  //         (student.qrCode?.toLowerCase().contains(query) ?? false);
  //   }).toList();
  // }

  List<StudentModel> get students => List.unmodifiable(_students);

  void searchStudents(String query) {
    _searchQuery = query;

    // Cancel the previous scheduled search.
    _searchDebounce?.cancel();

    // Invalidate any older API response immediately.
    _requestVersion++;

    // Wait briefly until the user stops typing.
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      final instituteId = _currentInstituteId;

      if (instituteId == null) return;

      loadStudents(instituteId);
    });
  }

  Future<void> loadStudents(int instituteId) async {
    _currentInstituteId = instituteId;

    final requestVersion = ++_requestVersion;
    final search = _searchQuery.trim();

    _students = [];
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getStudents(
        instituteId,
        search: search.isEmpty ? null : search,
      );

      // Ignore responses from old searches or institutes.
      if (_currentInstituteId != instituteId ||
          requestVersion != _requestVersion) {
        return;
      }

      // Backend already sorts students by name.
      _students = result;
    } catch (error) {
      if (_currentInstituteId != instituteId ||
          requestVersion != _requestVersion) {
        return;
      }

      debugPrint('Student loading error: $error');

      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      if (_currentInstituteId == instituteId &&
          requestVersion == _requestVersion) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
  // Later, after successful student registration,
  // call loadStudents(instituteId) to refresh the list.
}
