import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/services/teacher_registration_service.dart';
import '../common/find_existing_person_screen.dart';
import 'register_teacher_form_screen.dart';
// import '../../models/master_subject_model.dart';
import '../../providers/master_subject_provider.dart';

class FindTeacherScreen extends StatelessWidget {
  final int instituteId;

  const FindTeacherScreen({super.key, required this.instituteId});

  @override
  Widget build(BuildContext context) {
    final service = TeacherRegistrationService();

    return FindExistingPersonScreen(
      title: 'Register teacher',
      searchHint: 'NIC, mobile, teacher number or name',

      // No QR scanner for teachers.
      enableQrScanner: false,

      onSearch: service.searchExistingTeachers,

      onRegisterNew: (context) async {
        // Get the existing providers before navigating.
        final selectedInstituteProvider = context
            .read<SelectedInstituteProvider>();

        final registered = await Navigator.push<bool>(
          context,
          MaterialPageRoute(
            builder: (_) => MultiProvider(
              providers: [
                ChangeNotifierProvider<SelectedInstituteProvider>.value(
                  value: selectedInstituteProvider,
                ),
                ChangeNotifierProvider<MasterSubjectProvider>(
                  create: (_) => MasterSubjectProvider(),
                ),
              ],
              child: RegisterTeacherFormScreen(instituteId: instituteId),
            ),
          ),
        );

        if (!context.mounted) return;

        if (registered == true) {
          Navigator.pop(context, true);
        }
      },

      onPersonSelected: (context, teacher) {
        // Open existing-teacher confirmation screen to register the teacher at this institute.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Existing teacher registration will be added later.'),
          ),
        );
      },
    );
  }
}
