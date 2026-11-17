import 'package:flutter/material.dart';

import '../core/services/master_subject_service.dart';
import '../models/master_subject_model.dart';

class MasterSubjectProvider extends ChangeNotifier {
  final MasterSubjectService _service = MasterSubjectService();

  List<MasterSubjectModel> _subjects = [];

  bool isLoading = false;

  String? errorMessage;

  List<MasterSubjectModel> get subjects => _subjects;

  Future<void> loadSubjects() async {
    if (_subjects.isNotEmpty) return;

    isLoading = true;
    notifyListeners();

    try {
      _subjects = await _service.getSubjects();
      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }
}
