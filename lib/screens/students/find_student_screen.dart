import 'package:flutter/material.dart';

import '../../core/services/student_registration_service.dart';
import '../common/find_existing_person_screen.dart';
import 'register_student_form_screen.dart';
import 'link_existing_student_screen.dart';

class FindStudentScreen extends StatelessWidget {
  final int instituteId;

  const FindStudentScreen({super.key, required this.instituteId});

  @override
  Widget build(BuildContext context) {
    final service = StudentRegistrationService();

    return FindExistingPersonScreen(
      title: 'Register student',
      searchHint: 'Student no., QR code, NIC or mobile',
      enableQrScanner: true,

      onSearch: service.searchExistingStudents,

      onRegisterNew: (context) async {
        final created = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => RegisterStudentFormScreen(instituteId: instituteId),
          ),
        );

        if (!context.mounted) return;

        if (created == true) {
          Navigator.of(context).pop(true);
        }
      },
      onPersonSelected: (context, student) {
        if (student['inThisInstitute'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'This student is already registered at this institute.',
              ),
            ),
          );
          return;
        }

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LinkExistingStudentScreen(student: student),
          ),
        );
      },
    );
  }
}
