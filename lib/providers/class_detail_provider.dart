import 'package:flutter/material.dart';

import '../core/services/class_detail_service.dart';
import '../models/class_detail_model.dart';

class ClassDetailProvider extends ChangeNotifier {
  final ClassDetailService _service = ClassDetailService();

  bool isLoading = false;

  String? error;

  ClassDetailApiModel? classDetail;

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
}
