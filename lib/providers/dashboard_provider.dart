import 'package:flutter/material.dart';

import '../core/services/dashboard_service.dart';
import '../models/dashboard_stat_model.dart';
import '../models/notice_model.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _service = DashboardService();

  bool isLoading = false;
  String? errorMessage;

  List<NoticeModel> notices = [];

  Map<String, List<DashboardStatModel>> stats = {};

  Future<void> loadDashboard(int instituteId) async {
    isLoading = true;
    errorMessage = null;

    // Clear previous institute's data.
    notices = [];
    stats = {};

    notifyListeners();

    try {
      stats = await _service.getDashboardStats(instituteId);

      // TO DO: Map real API alerts to NoticeModel.
      // No hardcoded notices are displayed.
      notices = [];

      debugPrint('Dashboard Provider loaded successfully');
    } catch (e) {
      errorMessage = 'Failed to load dashboard data.';
      debugPrint('Dashboard error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
