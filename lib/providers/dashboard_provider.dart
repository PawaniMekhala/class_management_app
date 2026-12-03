import 'package:flutter/material.dart';

import '../models/dashboard_session_model.dart';
import '../core/services/dashboard_service.dart';
import '../models/dashboard_stat_model.dart';
import '../models/notice_model.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _service = DashboardService();

  bool isLoading = false;
  String? errorMessage;

  List<NoticeModel> notices = [];

  List<DashboardSessionModel> sessions = [];

  Map<String, List<DashboardStatModel>> stats = {};

  Future<void> loadDashboard(int instituteId) async {
    isLoading = true;
    errorMessage = null;

    // Clear previous institute's data.
    notices = [];
    sessions = [];
    stats = {};

    notifyListeners();

    try {
      final dashboardData = await _service.getDashboardData(instituteId);

      stats = dashboardData.stats;
      notices = dashboardData.notices;
      sessions = dashboardData.sessions;

      debugPrint('Dashboard Provider loaded successfully');
      debugPrint('Loaded ${stats.length} dashboard groups');
      debugPrint('Loaded ${notices.length} dashboard alerts');
      debugPrint('Loaded ${sessions.length} today sessions');
    } catch (e) {
      errorMessage = 'Failed to load dashboard data.';
      debugPrint('Dashboard error: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
