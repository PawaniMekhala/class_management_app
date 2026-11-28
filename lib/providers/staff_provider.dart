import 'package:flutter/material.dart';

import '../core/services/staff_service.dart';
import '../models/staff_model.dart';

class StaffProvider extends ChangeNotifier {
  final StaffService _service = StaffService();

  List<StaffModel> _staff = [];
  List<StaffModel> get allStaff => List.unmodifiable(_staff);

  bool isLoading = false;
  String? errorMessage;

  String _searchQuery = '';

  bool isSaving = false;

  // Register a new staff member and return the API creation result.
  Future<Map<String, dynamic>?> createStaff({
    required int instituteId,
    required String name,
    required String mobile,
    required String email,
    required String role,
    required String roleId,
    String? designation,
  }) async {
    if (isSaving) return null;

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      final creationResult = await _service.createStaff(
        instituteId: instituteId,
        name: name,
        mobile: mobile,
        email: email,
        role: role,
        roleId: roleId,
        designation: designation,
      );

      _staff = await _service.getStaff(instituteId);
      _searchQuery = '';

      return creationResult;
    } catch (error) {
      errorMessage = 'Unable to register staff: $error';
      return null;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  // Update an existing staff member.
  Future<bool> updateStaff(StaffModel updatedStaff) async {
    if (isSaving) return false;

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.updateStaff(updatedStaff);

      _staff = await _service.getStaff(updatedStaff.instituteId);
      _searchQuery = '';

      return true;
    } catch (error) {
      errorMessage = 'Unable to update staff: $error';
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  // Activate or disable a staff member.
  Future<bool> setStaffStatus({
    required String staffId,
    required String status,
    required int instituteId,
  }) async {
    if (isSaving) return false;

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.setStaffStatus(staffId: staffId, status: status);

      _staff = await _service.getStaff(instituteId);
      return true;
    } catch (error) {
      errorMessage = 'Unable to update staff status: $error';
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  // Reset a staff member's password and return temporary credentials.
  Future<Map<String, dynamic>?> resetStaffPassword({
    required String staffId,
  }) async {
    if (isSaving) return null;

    isSaving = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.resetStaffPassword(staffId: staffId);

      return result;
    } catch (error) {
      errorMessage = 'Unable to reset staff password: $error';
      return null;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  List<StaffModel> get staff {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return List.unmodifiable(_staff);
    }

    return _staff.where((member) {
      return member.name.toLowerCase().contains(query) ||
          member.username.toLowerCase().contains(query) ||
          member.mobile.contains(query) ||
          member.staffCode.toLowerCase().contains(query) ||
          member.role.toLowerCase().contains(query);
    }).toList();
  }

  Future<StaffModel?> getStaffById({
    required String staffId,
    required int instituteId,
  }) async {
    errorMessage = null;
    notifyListeners();

    try {
      return await _service.getStaffById(
        staffId: staffId,
        instituteId: instituteId,
      );
    } catch (error) {
      errorMessage = 'Unable to load staff details: $error';
      notifyListeners();
      return null;
    }
  }

  Future<void> loadStaff(int instituteId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _staff = await _service.getStaff(instituteId);
    } catch (error) {
      errorMessage = 'Unable to load staff.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void searchStaff(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }
}
