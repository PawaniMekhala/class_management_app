// import 'package:flutter/foundation.dart';

// import '../core/services/class_service.dart';
// import '../core/services/class_api_service.dart';
// // import '../core/mappers/class_mapper.dart';
// import '../models/class_model.dart';

// class ClassProvider extends ChangeNotifier {
//   final ClassApiService _apiService = ClassApiService();
//   final ClassService _localService = ClassService();

//   List<InstituteClass> _classes = [];
//   String _query = '';
//   int? _instituteId;

//   bool isLoading = false;
//   String? errorMessage;

//   List<InstituteClass> get classes {
//     final search = _query.trim().toLowerCase();

//     return _classes.where((item) {
//       return item.name.toLowerCase().contains(search) ||
//           item.code.toLowerCase().contains(search) ||
//           item.subject.toLowerCase().contains(search) ||
//           item.teachers.any(
//             (teacher) => teacher.name.toLowerCase().contains(search),
//           );
//     }).toList();
//   }

//   List<InstituteClass> get allClasses => List.unmodifiable(_classes);

//   void searchClasses(String value) {
//     _query = value;
//     notifyListeners();
//   }

//   Future<void> loadClasses(int instituteId) async {
//     _instituteId = instituteId;
//     _classes = [];
//     _query = '';
//     isLoading = true;
//     errorMessage = null;
//     notifyListeners();

//     try {
//       // Fetch class data from the backend API.
//       final result = await _apiService.getClasses();

//       if (_instituteId != instituteId) return;

//       _classes = result;
//     } catch (e) {
//       if (_instituteId != instituteId) return;

//       errorMessage = 'Unable to load classes.';
//       debugPrint('CLASS LOAD ERROR: $e');
//     } finally {
//       if (_instituteId == instituteId) {
//         isLoading = false;
//         notifyListeners();
//       }
//     }
//   }

//   // Retained for compatibility with existing local workflows.
//   Future<void> addClass(InstituteClass item) async {
//     final created = await _localService.createClass(item);

//     if (_instituteId == item.instituteId) {
//       _classes.add(created);
//       notifyListeners();
//     }
//   }

//   // Retained for screens that currently generate upcoming sessions locally.
//   List<ClassSession> upcomingSessions(InstituteClass item, {int days = 28}) {
//     final sessions = <ClassSession>[];
//     final today = DateTime.now();

//     for (
//       var day = today;
//       day.isBefore(today.add(Duration(days: days)));
//       day = day.add(const Duration(days: 1))
//     ) {
//       for (final slot in item.slots) {
//         if (slot.weekday == day.weekday) {
//           sessions.add(
//             ClassSession(
//               date: day,
//               startTime: slot.startTime,
//               endTime: slot.endTime,
//               hallName: slot.hallName,
//             ),
//           );
//         }
//       }
//     }

//     return sessions;
//   }
// }

import 'package:flutter/foundation.dart';

import '../core/services/class_service.dart';
import '../core/services/class_api_service.dart';
import '../models/class_model.dart';
import '../models/class_api_model.dart';

class ClassProvider extends ChangeNotifier {
  final ClassApiService _apiService = ClassApiService();
  final ClassService _localService = ClassService();

  // Existing legacy class list — retained for compatibility.
  List<InstituteClass> _classes = [];

  // New API class list — uses backend data directly.
  List<ClassApiModel> _apiClasses = [];

  String _query = '';
  int? _instituteId;

  bool isLoading = false;
  String? errorMessage;

  bool isApiLoading = false;
  String? apiErrorMessage;

  List<InstituteClass> get classes {
    final search = _query.trim().toLowerCase();

    return _classes.where((item) {
      return item.name.toLowerCase().contains(search) ||
          item.code.toLowerCase().contains(search) ||
          item.subject.toLowerCase().contains(search) ||
          item.teachers.any(
            (teacher) => teacher.name.toLowerCase().contains(search),
          );
    }).toList();
  }

  List<InstituteClass> get allClasses => List.unmodifiable(_classes);

  // Direct API-model data for the new Classes screen.
  List<ClassApiModel> get apiClasses => List.unmodifiable(_apiClasses);

  void searchClasses(String value) {
    _query = value;
    notifyListeners();
  }

  // Existing loader — retained for screens using InstituteClass.
  Future<void> loadClasses(int instituteId) async {
    _instituteId = instituteId;
    _classes = [];
    _query = '';
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.getClasses();

      if (_instituteId != instituteId) return;

      _classes = result;
    } catch (e) {
      if (_instituteId != instituteId) return;

      errorMessage = 'Unable to load classes.';
      debugPrint('CLASS LOAD ERROR: $e');
    } finally {
      if (_instituteId == instituteId) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  // New loader — fetches ClassApiModel directly without converting it.
  Future<void> loadApiClasses() async {
    isApiLoading = true;
    apiErrorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.getApiClasses();
      _apiClasses = result;
    } catch (e) {
      apiErrorMessage = 'Unable to load classes.';
      debugPrint('API CLASS LOAD ERROR: $e');
    } finally {
      isApiLoading = false;
      notifyListeners();
    }
  }

  // Retained for compatibility with existing local workflows.
  Future<void> addClass(InstituteClass item) async {
    final created = await _localService.createClass(item);

    if (_instituteId == item.instituteId) {
      _classes.add(created);
      notifyListeners();
    }
  }

  // Retained for screens that currently generate upcoming sessions locally.
  List<ClassSession> upcomingSessions(InstituteClass item, {int days = 28}) {
    final sessions = <ClassSession>[];
    final today = DateTime.now();

    for (
      var day = today;
      day.isBefore(today.add(Duration(days: days)));
      day = day.add(const Duration(days: 1))
    ) {
      for (final slot in item.slots) {
        if (slot.weekday == day.weekday) {
          sessions.add(
            ClassSession(
              date: day,
              startTime: slot.startTime,
              endTime: slot.endTime,
              hallName: slot.hallName,
            ),
          );
        }
      }
    }

    return sessions;
  }
}
