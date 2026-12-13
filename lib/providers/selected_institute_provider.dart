import 'package:flutter/material.dart';

import '../models/institute_model.dart';
import '../models/module_permission_model.dart';

class SelectedInstituteProvider extends ChangeNotifier {
  final List<InstituteModel> institutes;

  InstituteModel selectedInstitute;

  List<ModulePermissionModel> _permissions = [];
  bool _hasLoadedPermissions = false;

  SelectedInstituteProvider({
    required this.institutes,
    required this.selectedInstitute,
  });

  List<ModulePermissionModel> get permissions =>
      List.unmodifiable(_permissions);

  bool get hasLoadedPermissions => _hasLoadedPermissions;

  int get selectedInstituteId => selectedInstitute.id;

  String? get selectedInstituteApiId => selectedInstitute.apiInstituteId;

  String get selectedRole => selectedInstitute.role;

  void setPermissions(List<ModulePermissionModel> permissions) {
    _permissions = List.of(permissions);
    _hasLoadedPermissions = true;
    notifyListeners();
  }

  void clearPermissions() {
    _permissions = [];
    _hasLoadedPermissions = false;
    notifyListeners();
  }

  // Common permission checker
  bool _hasPermission(
    String moduleName,
    bool Function(ModulePermissionModel) check,
  ) {
    if (!_hasLoadedPermissions) return false;

    for (final permission in _permissions) {
      if (permission.module.toLowerCase() == moduleName.toLowerCase()) {
        return check(permission);
      }
    }

    return false;
  }

  // bool canViewModule(String moduleName) {
  //   return _hasPermission(moduleName, (p) => p.canView);
  // }

  bool canViewModule(String moduleName) {
    if (selectedInstitute.roleCode?.toUpperCase() == 'OWNER' ||
        selectedInstitute.accessType?.toLowerCase() == 'owner') {
      if (moduleName.toLowerCase() == 'expenses' ||
          moduleName.toLowerCase() == 'expense categories') {
        return true;
      }
    }

    return _hasPermission(moduleName, (p) => p.canView);
  }

  // bool canCreateModule(String moduleName) {
  //   return _hasPermission(moduleName, (p) => p.canCreate);
  // }

  bool canCreateModule(String moduleName) {
    if (selectedInstitute.roleCode?.toUpperCase() == 'OWNER' ||
        selectedInstitute.accessType?.toLowerCase() == 'owner') {
      if (moduleName.toLowerCase() == 'expenses' ||
          moduleName.toLowerCase() == 'expense categories') {
        return true;
      }
    }

    return _hasPermission(moduleName, (p) => p.canCreate);
  }

  bool canEditModule(String moduleName) {
    if (selectedInstitute.roleCode?.toUpperCase() == 'OWNER' ||
        selectedInstitute.accessType?.toLowerCase() == 'owner') {
      if (moduleName.toLowerCase() == 'expenses' ||
          moduleName.toLowerCase() == 'expense categories') {
        return true;
      }
    }

    return _hasPermission(moduleName, (p) => p.canEdit);
  }

  bool canDeleteModule(String moduleName) {
    if (selectedInstitute.roleCode?.toUpperCase() == 'OWNER' ||
        selectedInstitute.accessType?.toLowerCase() == 'owner') {
      if (moduleName.toLowerCase() == 'expenses' ||
          moduleName.toLowerCase() == 'expense categories') {
        return true;
      }
    }

    return _hasPermission(moduleName, (p) => p.canDelete);
  }

  bool canApproveModule(String moduleName) {
    if (selectedInstitute.roleCode?.toUpperCase() == 'OWNER' ||
        selectedInstitute.accessType?.toLowerCase() == 'owner') {
      if (moduleName.toLowerCase() == 'expenses' ||
          moduleName.toLowerCase() == 'expense categories') {
        return true;
      }
    }
    return _hasPermission(moduleName, (p) => p.canApprove);
  }

  // bool canEditModule(String moduleName) {
  //   return _hasPermission(moduleName, (p) => p.canEdit);
  // }

  // bool canDeleteModule(String moduleName) {
  //   return _hasPermission(moduleName, (p) => p.canDelete);
  // }

  // bool canApproveModule(String moduleName) {
  //   return _hasPermission(moduleName, (p) => p.canApprove);
  // }

  void selectInstitute(InstituteModel institute) {
    final isAllowed = institutes.any(
      (item) =>
          item.apiInstituteId == institute.apiInstituteId &&
          item.accessType == institute.accessType &&
          item.roleCode == institute.roleCode,
    );

    if (!isAllowed) return;

    final isSameSelection =
        selectedInstitute.apiInstituteId == institute.apiInstituteId &&
        selectedInstitute.accessType == institute.accessType &&
        selectedInstitute.roleCode == institute.roleCode;

    if (isSameSelection) return;

    selectedInstitute = institute;

    // Prevent permissions from the previous institute being reused.
    _permissions = [];
    _hasLoadedPermissions = false;

    notifyListeners();
  }
}
