import 'package:flutter/material.dart';

import '../../models/institute_model.dart';
import '../../screens/dashboard/institute_dashboard_screen.dart';

class RoleDashboardRouter {
  static Widget getDashboard({
    required InstituteModel institute,
    required String userName,
  }) {
    // Every role uses the same dashboard.
    // Module access is controlled separately by API permissions.
    return InstituteDashboardScreen(institute: institute, userName: userName);
  }
}
