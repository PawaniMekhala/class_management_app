// import '../../models/student_detail_model.dart';

// class StudentDetailService {
//   Future<StudentDetailModel> getStudentDetails({
//     required int instituteId,
//     required int studentId,
//     required String studentName,
//     required String studentCode,
//     required String grade,
//   }) async {
//     // TO DO: BACKEND INTEGRATION
//     // GET /api/institutes/{instituteId}/students/{studentId}
//     //
//     // final response = await dio.get(
//     //   '/api/institutes/$instituteId/students/$studentId',
//     // );
//     // return StudentDetailModel.fromJson(response.data);

//     await Future.delayed(const Duration(milliseconds: 500));

//     // Temporary demonstration data.
//     return StudentDetailModel(
//       id: studentId,
//       instituteId: instituteId,
//       name: studentName,
//       studentCode: studentCode,
//       username: 'sipgam-stu001',
//       grade: grade,
//       qrValue: 'STUDENT:$studentId:$studentCode',
//       // isActive: true,
//       instituteCount: 2,
//       instituteRegistration: StudentInstituteRegistration(
//         instituteId: instituteId,
//         grade: grade,
//         status: 'active',
//         admissionDate: DateTime(2026, 9, 4),
//         registrationFeePaid: 1500.00,
//         currency: 'LKR',
//       ),
//       dateOfBirth: 'Jun 15, 2009',
//       gender: 'Female',
//       school: 'Local school · Sinhala · Physical Science',
//       mobile: '0763000001',
//       whatsapp: '0763000001',
//       address: 'No. 11, Temple Road\nGampaha, Gampaha',
//       // admission: 'Sep 4, 2026 · registration fee LKR 1500.00',
//       guardians: const [
//         StudentGuardianModel(
//           name: 'Kumari Silva',
//           relationship: 'Mother',
//           mobile: '0773000001',
//           isPrimary: true,
//           isEmergency: true,
//         ),
//       ],
//       classes: const [
//         StudentEnrolledClassModel(
//           id: 1,
//           name: '2027 A/L Combined Maths – Sunday Paper Class',
//           code: 'SIPGAM-CL0012',
//           paymentType: 'Seminar – one time',
//           isActive: true,
//         ),
//         StudentEnrolledClassModel(
//           id: 2,
//           name: '2027 A/L Combined Maths (Theory)',
//           code: 'SIPGAM-CL0001',
//           paymentType: 'A/L monthly fee',
//           isActive: true,
//         ),
//         StudentEnrolledClassModel(
//           id: 3,
//           name: '2027 A/L Physics (Theory)',
//           code: 'SIPGAM-CL0003',
//           paymentType: 'A/L monthly fee',
//           isActive: true,
//         ),
//       ],
//     );
//   }
// }

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../services/token_storage_service.dart';
import '../../models/student_detail_model.dart';

class StudentDetailService {
  final TokenStorageService _tokenStorage = TokenStorageService();

  Future<StudentDetailModel> getStudentDetails({
    required String studentId,
    required int instituteId,
    required int localId,
  }) async {
    final token = await _tokenStorage.getAccessToken();

    if (token == null || token.isEmpty) {
      throw Exception('No institute access token found.');
    }

    final uri = Uri.parse(ApiConfig.studentGetById)
        .replace(queryParameters: {'studentId': studentId});

    try {
      final response = await http
          .get(
            uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid server response.');
      }

      if (response.statusCode != 200 || decoded['isSuccess'] != true) {
        throw Exception(
          decoded['message']?.toString() ?? 'Failed to load student details.',
        );
      }

      final wrapper = decoded['data'];

      if (wrapper is! Map || wrapper['data'] is! Map) {
        throw Exception('Student details were not returned.');
      }

      final studentJson = Map<String, dynamic>.from(wrapper['data'] as Map);

      return StudentDetailModel.fromApiJson(
        studentJson,
        localId: localId,
        instituteId: instituteId,
      );
    } on TimeoutException {
      throw Exception('Student details request timed out.');
    }
  }
}
