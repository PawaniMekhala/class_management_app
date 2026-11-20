import 'package:flutter/material.dart';

import '../core/services/master_subject_service.dart';
import '../models/master_subject_model.dart';

class MasterSubjectProvider extends ChangeNotifier {
  final MasterSubjectService _service = MasterSubjectService();

  List<MasterSubjectModel> _subjects = [];

  bool isLoading = false;

  String? errorMessage;

  List<MasterSubjectModel> get subjects => _subjects;

  Future<void> loadMasterSubjects() async {
    if (_subjects.isNotEmpty) return;

    isLoading = true;
    notifyListeners();

    try {
      _subjects = await _service.getMasterSubjects();
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  List<MasterSubjectModel> byCategory(String category) {
    return _subjects.where((e) => e.educationCategory == category).toList();
  }
}
