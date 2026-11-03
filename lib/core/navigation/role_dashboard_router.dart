import 'package:flutter/material.dart';

import '../../models/institute_model.dart';
import '../../screens/dashboard/institute_dashboard_screen.dart';

class RoleDashboardRouter {
  static Widget getDashboard({
    required InstituteModel institute,
    required String userName,
  }) {
    final role = institute.roleCode?.trim().toUpperCase() ?? '';
    final accessType = institute.accessType?.trim().toUpperCase() ?? '';

    // OWNER AND INSTITUTE ADMIN
    if (accessType == 'OWNER' ||
        role == 'OWNER' ||
        role == 'ADMIN' ||
        role == 'INSTITUTE_ADMIN') {
      return InstituteDashboardScreen(institute: institute, userName: userName);
    }

    // TEACHER
    if (accessType == 'TEACHER' || role == 'TEACHER') {
      // TO DO: Replace with TeacherDashboardScreen
      return _dashboardNotAvailable('Teacher');
    }

    // STUDENT
    if (accessType == 'STUDENT' || role == 'STUDENT') {
      // TO DO: Replace with StudentDashboardScreen
      return _dashboardNotAvailable('Student');
    }

    // CASHIER
    if (role == 'CASHIER') {
      // TO DO: Replace with CashierDashboardScreen
      return _dashboardNotAvailable('Cashier');
    }

    // GATE OFFICER
    if (role == 'GATE_OFFICER') {
      // TO DO: Replace with GateOfficerDashboardScreen
      return _dashboardNotAvailable('Gate Officer');
    }

    // TUTE DISTRIBUTOR
    if (role == 'TUTE_DISTRIBUTOR') {
      // TO DO: Replace with TuteDistributorDashboardScreen
      return _dashboardNotAvailable('Tute Distributor');
    }

    // Unknown role: do not grant Admin access.
    return _dashboardNotAvailable(institute.role);
  }

  static Widget _dashboardNotAvailable(String role) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Center(
        child: Text(
          'Dashboard for $role is not available yet.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
