import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/selected_institute_provider.dart';
import '../../widgets/cards/module_card.dart';
import '../../widgets/common/institute_dropdown.dart';
import '../../widgets/common/app_bottom_nav_bar.dart';
import '../../providers/profile_provider.dart';
import '../profile/profile_screen.dart';
import '../../providers/student_provider.dart';
import '../students/students_screen.dart';
import '../../providers/teacher_provider.dart';
import '../teachers/teachers_screen.dart';
import '../../providers/academic_subject_provider.dart';
import '../../providers/master_subject_provider.dart';
import '../academic/academic_screen.dart';
import '../../providers/academic_course_provider.dart';
import '../../providers/payment_plan_provider.dart';
import '../../providers/hall_provider.dart';
import '../halls/halls_screen.dart';
import '../../providers/class_provider.dart';
import '../classes/classes_screen.dart';
import '../../providers/enrollment_provider.dart';
import '../enrollment/enrollment_screen.dart';
import '../payments/payments_screen.dart';
import '../../providers/payment_provider.dart';
import '../../providers/outstanding_provider.dart';
import '../../providers/refund_provider.dart';
import '../attendance/attendance_screen.dart';
import '../../providers/attendance_provider.dart';
import '../tutes/tutes_screen.dart';
import '../../providers/tute_provider.dart';
import '../../providers/staff_provider.dart';
import '../staff/staff_screen.dart';
import '../../providers/staff_role_provider.dart';
import '../institute_settings/institute_settings_screen.dart';
import '../../providers/teacher_leave_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../expenses/expenses_screen.dart';

class ModulesScreen extends StatelessWidget {
  final String userName;

  const ModulesScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    final instituteProvider = context.watch<SelectedInstituteProvider>();

    return Scaffold(
      backgroundColor: AppColors.authBackground,

      appBar: AppBar(
        backgroundColor: AppColors.authBackground,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: const Text(
          'Modules',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          const Text(
            'Institute',
            style: TextStyle(fontSize: 11, color: AppColors.authIcon),
          ),

          const SizedBox(height: 5),

          InstituteDropdown(
            selectedInstitute: instituteProvider.selectedInstitute,
            institutes: instituteProvider.institutes,
            onChanged: (institute) {
              if (institute.apiInstituteId ==
                      instituteProvider.selectedInstitute.apiInstituteId &&
                  institute.accessType ==
                      instituteProvider.selectedInstitute.accessType &&
                  institute.roleCode ==
                      instituteProvider.selectedInstitute.roleCode) {
                return;
              }

              AppMessageDialog.show(
                context,
                title: 'Switch Institute',
                message:
                    'Please use Switch Institute to change your institute.',
                type: AppMessageType.info,
              );
            },
          ),

          const SizedBox(height: 12),

          // Students module card
          if (instituteProvider.canViewModule('Students'))
            ModuleCard(
              title: 'Students',
              description:
                  'Register students, profiles, guardians and approvals.',
              icon: Icons.school_outlined,
              onTap: () {
                // Get the existing institute provider.
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider.value(value: instituteProvider),

                        ChangeNotifierProvider(
                          create: (_) => StudentProvider(),
                        ),
                      ],
                      child: const StudentsScreen(),
                    ),
                  ),
                );
              },
            ),

          // Teachers module card
          if (instituteProvider.canViewModule('Teachers'))
            ModuleCard(
              title: 'Teachers',
              description: 'Teacher registration and subject allocation.',
              icon: Icons.person_outline,
              onTap: () {
                final selectedInstituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: selectedInstituteProvider,
                        ),

                        ChangeNotifierProvider<TeacherProvider>(
                          create: (_) => TeacherProvider(),
                        ),

                        ChangeNotifierProvider<TeacherLeaveProvider>(
                          create: (_) => TeacherLeaveProvider(),
                        ),

                        ChangeNotifierProvider<HallProvider>(
                          create: (context) {
                            final provider = HallProvider();

                            provider.loadHalls(
                              selectedInstituteProvider.selectedInstituteId,
                            );

                            return provider;
                          },
                        ),
                      ],
                      child: const TeachersScreen(),
                    ),
                  ),
                );
              },
            ),

          // Classes module card
          if (instituteProvider.canViewModule('Classes'))
            ModuleCard(
              title: 'Classes',
              description: 'Classes, timetable and class sessions.',
              icon: Icons.groups_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),
                        ChangeNotifierProvider<ClassProvider>(
                          create: (_) => ClassProvider(),
                        ),
                      ],
                      child: const ClassesScreen(),
                    ),
                  ),
                );
              },
            ),

          // Enrollment module card
          if (instituteProvider.canViewModule('Enrollment'))
            ModuleCard(
              title: 'Enrollment',
              description: 'Enroll students into classes.',
              icon: Icons.how_to_reg_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),
                        ChangeNotifierProvider<EnrollmentProvider>(
                          create: (_) => EnrollmentProvider(),
                        ),
                      ],
                      child: const EnrollmentScreen(),
                    ),
                  ),
                );
              },
            ),

          // Attendance module card
          if (instituteProvider.canViewModule('Attendance'))
            ModuleCard(
              title: 'Attendance',
              description: 'QR check-in / check-out and attendance records.',
              icon: Icons.fact_check_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),
                        ChangeNotifierProvider<StudentProvider>(
                          create: (_) => StudentProvider(),
                        ),
                        ChangeNotifierProvider<ClassProvider>(
                          create: (_) => ClassProvider(),
                        ),
                        ChangeNotifierProvider<EnrollmentProvider>(
                          create: (_) => EnrollmentProvider(),
                        ),
                        ChangeNotifierProvider<AttendanceProvider>(
                          create: (_) => AttendanceProvider(),
                        ),
                      ],
                      child: const AttendanceScreen(),
                    ),
                  ),
                );
              },
            ),

          // Payments module card
          if (instituteProvider.canViewModule('Payments'))
            ModuleCard(
              title: 'Payments',
              description: 'Fees, payment collection, receipts and refunds.',
              icon: Icons.payments_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                final selectedInstituteId =
                    instituteProvider.selectedInstituteId;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),

                        ChangeNotifierProvider<PaymentProvider>(
                          create: (_) => PaymentProvider(),
                        ),

                        ChangeNotifierProvider<OutstandingProvider>(
                          create: (_) => OutstandingProvider(),
                        ),

                        ChangeNotifierProvider<RefundProvider>(
                          create: (_) => RefundProvider(),
                        ),
                      ],
                      child: PaymentsScreen(instituteId: selectedInstituteId),
                    ),
                  ),
                );
              },
            ),

          // Expenses module card
          if (instituteProvider.canViewModule('Expenses'))
            ModuleCard(
              title: 'Expenses',
              description: 'Record and manage institute expenses.',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () {
                final selectedInstituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: selectedInstituteProvider,
                          child: ExpensesScreen(userName: userName),
                        ),
                  ),
                );
              },
            ),

          // Tutes module card
          if (instituteProvider.canViewModule('Materials'))
            ModuleCard(
              title: 'Tutes',
              description: 'Tutes and learning materials, distribution.',
              icon: Icons.menu_book_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                final profileProvider = context.read<ProfileProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),

                        ChangeNotifierProvider<ProfileProvider>.value(
                          value: profileProvider,
                        ),

                        ChangeNotifierProvider<TuteProvider>(
                          create: (_) => TuteProvider(),
                        ),

                        ChangeNotifierProvider<ClassProvider>(
                          create: (_) => ClassProvider(),
                        ),

                        ChangeNotifierProvider<EnrollmentProvider>(
                          create: (_) => EnrollmentProvider(),
                        ),

                        ChangeNotifierProvider<AttendanceProvider>(
                          create: (_) => AttendanceProvider(),
                        ),

                        ChangeNotifierProvider<StudentProvider>(
                          create: (_) => StudentProvider(),
                        ),
                      ],
                      child: const TutesScreen(),
                    ),
                  ),
                );
              },
            ),

          // Halls module card
          if (instituteProvider.canViewModule('Halls'))
            ModuleCard(
              title: 'Halls',
              description: 'Lecture halls, facilities and hall schedule.',
              icon: Icons.meeting_room_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),
                        ChangeNotifierProvider<HallProvider>(
                          create: (_) => HallProvider(),
                        ),

                        ChangeNotifierProvider<ProfileProvider>.value(
                          value: context.read<ProfileProvider>(),
                        ),
                      ],
                      child: const HallsScreen(),
                    ),
                  ),
                );
              },
            ),

          // Academic module card
          if (instituteProvider.canViewModule('Academic'))
            ModuleCard(
              title: 'Academic',
              description: 'Subjects, modules and courses.',
              icon: Icons.auto_stories_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),
                        ChangeNotifierProvider<AcademicSubjectProvider>(
                          create: (_) => AcademicSubjectProvider(),
                        ),
                        ChangeNotifierProvider(
                          create: (_) => MasterSubjectProvider(),
                        ),
                        ChangeNotifierProvider<AcademicCourseProvider>(
                          create: (_) => AcademicCourseProvider(),
                        ),
                        ChangeNotifierProvider<PaymentPlanProvider>(
                          create: (_) => PaymentPlanProvider(),
                        ),
                      ],
                      child: const AcademicScreen(),
                    ),
                  ),
                );
              },
            ),

          // Staff module card
          if (instituteProvider.canViewModule('Staff'))
            ModuleCard(
              title: 'Staff',
              description: 'Staff accounts and their roles.',
              icon: Icons.badge_outlined,
              onTap: () {
                final instituteProvider = context
                    .read<SelectedInstituteProvider>();

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MultiProvider(
                      providers: [
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: instituteProvider,
                        ),

                        ChangeNotifierProvider<StaffProvider>(
                          create: (_) => StaffProvider(),
                        ),

                        ChangeNotifierProvider<StaffRoleProvider>(
                          create: (_) => StaffRoleProvider(),
                        ),
                      ],
                      child: const StaffScreen(),
                    ),
                  ),
                );
              },
            ),

          // Settings module card
          if (instituteProvider.canViewModule('Settings'))
            ModuleCard(
              title: 'Settings',
              description: 'Institute Settings & Profile',
              icon: Icons.settings,
              onTap: () {
                final selectedInstituteProvider = context
                    .read<SelectedInstituteProvider>();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ChangeNotifierProvider<SelectedInstituteProvider>.value(
                          value: selectedInstituteProvider,
                          child: const InstituteSettingsScreen(),
                        ),
                  ),
                );
              },
            ),
        ],
      ),

      bottomNavigationBar: AppBottomNavBar(
        selectedIndex: 1,

        profilePhotoUrl: context.watch<ProfileProvider>().profile?.photoUrl,

        profilePhotoBytes: context.watch<ProfileProvider>().profilePhotoBytes,

        onTabSelected: (index) {
          if (index == 0) {
            Navigator.pop(context);
            return;
          }

          // MODULES
          if (index == 1) {
            return;
          }

          // PROFILE
          if (index == 2) {
            final profileProvider = context.read<ProfileProvider>();

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChangeNotifierProvider.value(
                  value: profileProvider,
                  child: const ProfileScreen(),
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
