// import '../../models/student_model.dart';

// class StudentService {
//   Future<List<StudentModel>> getStudents(int instituteId) async {
//     // TO DO: BACKEND API
//     // GET /api/institutes/{instituteId}/students
//     //
//     // Send the logged-in user's authentication token.
//     // The backend must verify access to instituteId.
//     //
//     // Replace the temporary list below with the API response.

//     await Future.delayed(const Duration(milliseconds: 300));

//     final students = [
//       StudentModel(
//         id: 1,
//         instituteId: 1,
//         name: 'Amila Senarath',
//         studentCode: 'SIPGAM-ST0001',
//         grade: 'Diploma',
//         admittedAt: DateTime(2026, 9, 4, 11, 0),
//         photoUrl: 'https://images.pexels.com/photos/16333664/pexels-photo-16333664.jpeg?_gl=1*s0cth*_ga*MjkwNTUxOTY4LjE3OTI5NjkwNTE.*_ga_8JE65Q40S6*czE3OTI5NjkwNTAkbzEkZzEkdDE3OTI5NjkxNTkkajIwJGwwJGgw',
//         qrCode: 'https://q.me-qr.com/ku9qglhw',
//       ),
//       StudentModel(
//         id: 2,
//         instituteId: 1,
//         name: 'Dinithi Weerasinghe',
//         studentCode: 'SIPGAM-ST0002',
//         grade: 'Diploma',
//         admittedAt: DateTime(2026, 9, 4, 10, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000002',
//       ),
//       StudentModel(
//         id: 3,
//         instituteId: 1,
//         name: 'Dulaj Rathnayake',
//         studentCode: 'SIPGAM-ST0003',
//         grade: 'Grade 13',
//         admittedAt: DateTime(2026, 9, 4, 9, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000003',
//       ),
//       StudentModel(
//         id: 4,
//         instituteId: 1,
//         name: 'Hiruni Jayasuriya',
//         studentCode: 'SIPGAM-ST0004',
//         grade: 'Grade 12',
//         admittedAt: DateTime(2026, 9, 4, 8, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000004',
//       ),
//       StudentModel(
//         id: 5,
//         instituteId: 1,
//         name: 'Ishini Karunaratne',
//         studentCode: 'SIPGAM-ST0005',
//         grade: 'Grade 10',
//         admittedAt: DateTime(2026, 9, 4, 7, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000005',
//       ),
//       StudentModel(
//         id: 6,
//         instituteId: 1,
//         name: 'Kavindu Perera',
//         studentCode: 'SIPGAM-ST0006',
//         grade: 'Grade 12',
//         admittedAt: DateTime(2026, 9, 4, 6, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000006',
//       ),
//       StudentModel(
//         id: 7,
//         instituteId: 1,
//         name: 'Nethmi Silva',
//         studentCode: 'SIPGAM-ST0007',
//         grade: 'Grade 12',
//         admittedAt: DateTime(2026, 9, 4, 5, 0),
//         instituteCount: 2,
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000007',
//       ),
//       StudentModel(
//         id: 8,
//         instituteId: 1,
//         name: 'Pasindu Dias',
//         studentCode: 'SIPGAM-ST0008',
//         grade: 'Grade 10',
//         admittedAt: DateTime(2026, 9, 4, 4, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000008',
//       ),
//       StudentModel(
//         id: 9,
//         instituteId: 1,
//         name: 'Sachini Fernando',
//         studentCode: 'SIPGAM-ST0009',
//         grade: 'Grade 12',
//         admittedAt: DateTime(2026, 9, 4, 3, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000009',
//       ),
//       StudentModel(
//         id: 10,
//         // instituteId: 2,
//         name: 'Amila Senarath',
//         studentCode: 'SIPGAM-ST0001',
//         grade: 'Diploma',
//         admittedAt: DateTime(2026, 9, 4, 11, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000010',
//       ),
//       StudentModel(
//         id: 11,
//         instituteId: 2,
//         name: 'Dinithi Weerasinghe',
//         studentCode: 'SIPGAM-ST0002',
//         grade: 'Diploma',
//         admittedAt: DateTime(2026, 9, 4, 10, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000011',
//       ),
//       StudentModel(
//         id: 12,
//         instituteId: 2,
//         name: 'Dulaj Rathnayake',
//         studentCode: 'SIPGAM-ST0003',
//         grade: 'Grade 13',
//         admittedAt: DateTime(2026, 9, 4, 9, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000012',
//       ),
//       StudentModel(
//         id: 13,
//         instituteId: 2,
//         name: 'Hiruni Jayasuriya',
//         studentCode: 'SIPGAM-ST0004',
//         grade: 'Grade 12',
//         admittedAt: DateTime(2026, 9, 4, 8, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000013',
//       ),
//       StudentModel(
//         id: 14,
//         instituteId: 2,
//         name: 'Ishini Karunaratne',
//         studentCode: 'SIPGAM-ST0005',
//         grade: 'Grade 10',
//         admittedAt: DateTime(2026, 9, 4, 7, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000014',
//       ),
//       StudentModel(
//         id: 15,
//         instituteId: 2,
//         name: 'Kavindu Perera',
//         studentCode: 'SIPGAM-ST0006',
//         grade: 'Grade 12',
//         admittedAt: DateTime(2026, 9, 4, 6, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000015',
//       ),
//       StudentModel(
//         id: 16,
//         instituteId: 2,
//         name: 'kavini Silva',
//         studentCode: 'SIPGAM-ST0007',
//         grade: 'Grade 6',
//         admittedAt: DateTime(2026, 9, 4, 8, 0),
//         photoUrl: 'https://example.com/photo.jpg',
//         qrCode: 'STUDENT000016',
//       ),
//     ];

//     // Demo data belongs to institute 1 only.
//     return students
//         .where((student) => student.instituteId == instituteId)
//         .toList();
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../models/student_model.dart';
import 'token_storage_service.dart';

class StudentService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<List<StudentModel>> getStudents(int instituteId) async {
    try {
      // Use the institute-level token saved by SelectInstitute.
      final accessToken = await _tokenStorage.getAccessToken();

      if (accessToken == null || accessToken.isEmpty) {
        throw Exception(
          'Institute session missing. Please select an institute again.',
        );
      }

      final uri = Uri.parse('https://mcleapi.dtl.lk/api/IMS/Student/GetAll');

      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('========== STUDENTS GET ALL API ==========');
      debugPrint('HTTP Status: ${response.statusCode}');

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid students response.');
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Unable to load students.',
        );
      }

      // API response: data -> data -> student list.
      final wrapper = decoded['data'];

      if (wrapper is! Map<String, dynamic>) {
        throw Exception('Student response data is missing.');
      }

      final studentData = wrapper['data'];

      if (studentData is! List) {
        throw Exception('Invalid student list.');
      }

      final students = studentData.asMap().entries.map((entry) {
        final studentJson = Map<String, dynamic>.from(entry.value as Map);

        return StudentModel.fromApiJson(
          studentJson,
          localId: entry.key + 1,
          localInstituteId: instituteId,
        );
      }).toList();

      debugPrint('Students API loaded successfully');
      debugPrint('Number of students: ${students.length}');

      return students;
    } on SocketException {
      throw Exception('Unable to connect to the server.');
    } on TimeoutException {
      throw Exception('Student request timed out.');
    } on FormatException {
      throw Exception('Invalid JSON response from the server.');
    }
  }
}
