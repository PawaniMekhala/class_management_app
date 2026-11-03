// import 'package:flutter/material.dart';

// import '../models/institute_model.dart';

// class SelectedInstituteProvider extends ChangeNotifier {
//   final List<InstituteModel> institutes;

//   InstituteModel _selectedInstitute;

//   SelectedInstituteProvider({
//     required this.institutes,
//     required this._selectedInstitute,
//   });

//   InstituteModel get selectedInstitute => _selectedInstitute;

//   int get selectedInstituteId => _selectedInstitute.id;

//   void selectInstitute(InstituteModel institute) {
//     if (_selectedInstitute.id == institute.id) return;

//     // Only allow selection from this admin's institute list.
//     if (!institutes.any((item) => item.id == institute.id)) return;

//     _selectedInstitute = institute;
//     notifyListeners();
//   }
// }

import 'package:flutter/material.dart';

import '../models/institute_model.dart';

class SelectedInstituteProvider extends ChangeNotifier {
  final List<InstituteModel> institutes;

  InstituteModel selectedInstitute;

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
