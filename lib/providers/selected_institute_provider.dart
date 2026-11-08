import 'package:flutter/material.dart';

import '../models/institute_model.dart';
import '../models/module_permission_model.dart';

class SelectedInstituteProvider extends ChangeNotifier {
  final List<InstituteModel> institutes;

  InstituteModel selectedInstitute;

  List<ModulePermissionModel> _permissions = [];

  List<ModulePermissionModel> get permissions =>
      List.unmodifiable(_permissions);

  bool get hasLoadedPermissions => _hasLoadedPermissions;

  bool _hasLoadedPermissions = false;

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

  bool canViewModule(String moduleName) {
    if (!_hasLoadedPermissions) return false;

    return _permissions.any(
      (permission) =>
          permission.module.toLowerCase() == moduleName.toLowerCase() &&
          permission.canView,
    );
  }

  bool canCreateModule(String moduleName) {
    if (!_hasLoadedPermissions) return false;

    return _permissions.any(
      (permission) =>
          permission.module.toLowerCase() == moduleName.toLowerCase() &&
          permission.canCreate,
    );
  }

  SelectedInstituteProvider({
    required this.institutes,
    required this.selectedInstitute,
  });

  int get selectedInstituteId => selectedInstitute.id;

  String? get selectedInstituteApiId => selectedInstitute.apiInstituteId;

  String get selectedRole => selectedInstitute.role;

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
    notifyListeners();
  }
}
