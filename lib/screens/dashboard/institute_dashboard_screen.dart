import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../contact_us_screen.dart';
import '../../models/institute_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/cards/notice_card.dart';
import '../../widgets/common/dashboard_section.dart';
import '../../widgets/common/app_bottom_nav_bar.dart';
import '../../providers/notification_provider.dart';
import 'notifications_screen.dart';
import '../../providers/selected_institute_provider.dart';
import 'modules_screen.dart';
import '../../providers/profile_provider.dart';
import '../profile/profile_screen.dart';

import '../../providers/student_provider.dart';
import '../../providers/class_provider.dart';
import '../../providers/enrollment_provider.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/payment_provider.dart';
import '../../providers/outstanding_provider.dart';
import '../../providers/refund_provider.dart';
import '../../providers/tute_provider.dart';

import '../attendance/attendance_screen.dart';
import '../payments/payments_screen.dart';
import '../tutes/tutes_screen.dart';

class InstituteDashboardScreen extends StatelessWidget {
  final InstituteModel institute;
  final String userName;

  const InstituteDashboardScreen({
    super.key,
    required this.institute,
    required this.userName,
  });

  String getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedInstitute = context
        .watch<SelectedInstituteProvider>()
        .selectedInstitute;

    final dashboard = context.watch<DashboardProvider>();
    final today = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

    final sectionOrder = [
      'Totals',
      'Today',
      'Attendance',
      'Money',
      'Tutes',
      'Finance',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F5FC),
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Text(
          selectedInstitute.name,
          style: const TextStyle(
            color: Color(0xFF293B78),
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          // Contact Us
          IconButton(
            tooltip: 'Contact Us',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactUsScreen()),
              );
            },
            icon: const Icon(
              Icons.support_agent_outlined,
              color: AppColors.authHeading,
            ),
          ),

          // Notifications
          Consumer<NotificationProvider>(
            builder: (context, notifications, child) {
              return Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      final notificationProvider = context
                          .read<NotificationProvider>();

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChangeNotifierProvider.value(
                            value: notificationProvider,
                            child: const NotificationsScreen(),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.notifications_none,
                      color: AppColors.authHeading,
                    ),
                  ),

                  if (notifications.unreadCount > 0)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          notifications.unreadCount > 99
                              ? '99+'
                              : '${notifications.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          // actions: [
          //   Stack(
          //     children: [
          //       IconButton(
          //         onPressed: () {
          //           // Notifications screen will be added later.
          //         },
          //         icon: const Icon(
          //           Icons.notifications_none,
          //           color: Color(0xFF293B78),
          //         ),
          //       ),
          //       Positioned(
          //         top: 6,
          //         right: 6,
          //         child: Container(
          //           padding: const EdgeInsets.all(4),
          //           decoration: const BoxDecoration(
          //             color: Color(0xFFEF4444),
          //             shape: BoxShape.circle,
          //           ),
          //           child: const Text(
          //             '2',
          //             style: TextStyle(color: Colors.white, fontSize: 9),
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          const SizedBox(width: 8),
        ],
      ),

      // Scrollable dashboard
      body: dashboard.isLoading
          ? const Center(child: CircularProgressIndicator())
          : dashboard.errorMessage != null
          ? Center(child: Text(dashboard.errorMessage!))
          : RefreshIndicator(
              onRefresh: () => dashboard.loadDashboard(selectedInstitute.id),
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                children: [
                  // Greeting
                  Text(
                    '${getGreeting()}, $userName',
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF293B78),
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${institute.role} · $today',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF75809C),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Dashboard quick access buttons
                  Builder(
                    builder: (context) {
                      final instituteProvider = context
                          .read<SelectedInstituteProvider>();

                      final canViewAttendance = instituteProvider.canViewModule(
                        'Attendance',
                      );
                      final canViewPayments = instituteProvider.canViewModule(
                        'Payments',
                      );
                      final canViewTutes = instituteProvider.canViewModule(
                        'Materials',
                      );

                      final shortcuts = [
                        if (canViewAttendance)
                          {
                            'title': 'Attendance',
                            'icon': Icons.fact_check_outlined,
                            'color': const Color(0xFF4F6BED),
                            'onTap': () {
                              final provider = context
                                  .read<SelectedInstituteProvider>();

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MultiProvider(
                                    providers: [
                                      ChangeNotifierProvider<
                                        SelectedInstituteProvider
                                      >.value(value: provider),
                                      ChangeNotifierProvider<StudentProvider>(
                                        create: (_) => StudentProvider(),
                                      ),
                                      ChangeNotifierProvider<ClassProvider>(
                                        create: (_) => ClassProvider(),
                                      ),
                                      ChangeNotifierProvider<
                                        EnrollmentProvider
                                      >(create: (_) => EnrollmentProvider()),
                                      ChangeNotifierProvider<
                                        AttendanceProvider
                                      >(create: (_) => AttendanceProvider()),
                                    ],
                                    child: const AttendanceScreen(),
                                  ),
                                ),
                              );
                            },
                          },
                        if (canViewPayments)
                          {
                            'title': 'Payments',
                            'icon': Icons.payments_outlined,
                            'color': const Color(0xFF16A085),
                            'onTap': () {
                              final provider = context
                                  .read<SelectedInstituteProvider>();

                              final instituteId = provider.selectedInstituteId;

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MultiProvider(
                                    providers: [
                                      ChangeNotifierProvider<
                                        SelectedInstituteProvider
                                      >.value(value: provider),
                                      ChangeNotifierProvider<PaymentProvider>(
                                        create: (_) => PaymentProvider(),
                                      ),
                                      ChangeNotifierProvider<
                                        OutstandingProvider
                                      >(create: (_) => OutstandingProvider()),
                                      ChangeNotifierProvider<RefundProvider>(
                                        create: (_) => RefundProvider(),
                                      ),
                                    ],
                                    child: PaymentsScreen(
                                      instituteId: instituteId,
                                    ),
                                  ),
                                ),
                              );
                            },
                          },
                        if (canViewTutes)
                          {
                            'title': 'Tutes',
                            'icon': Icons.menu_book_outlined,
                            'color': const Color(0xFFE59A35),
                            'onTap': () {
                              final instituteProvider = context
                                  .read<SelectedInstituteProvider>();

                              final profileProvider = context
                                  .read<ProfileProvider>();

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MultiProvider(
                                    providers: [
                                      ChangeNotifierProvider<
                                        SelectedInstituteProvider
                                      >.value(value: instituteProvider),
                                      ChangeNotifierProvider<
                                        ProfileProvider
                                      >.value(value: profileProvider),
                                      ChangeNotifierProvider<TuteProvider>(
                                        create: (_) => TuteProvider(),
                                      ),
                                      ChangeNotifierProvider<ClassProvider>(
                                        create: (_) => ClassProvider(),
                                      ),
                                      ChangeNotifierProvider<
                                        EnrollmentProvider
                                      >(create: (_) => EnrollmentProvider()),
                                      ChangeNotifierProvider<
                                        AttendanceProvider
                                      >(create: (_) => AttendanceProvider()),
                                      ChangeNotifierProvider<StudentProvider>(
                                        create: (_) => StudentProvider(),
                                      ),
                                    ],
                                    child: const TutesScreen(),
                                  ),
                                ),
                              );
                            },
                          },
                      ];

                      if (shortcuts.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return Row(
                        children: shortcuts.map((shortcut) {
                          final color = shortcut['color'] as Color;

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: shortcut['onTap'] as VoidCallback,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.04,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        shortcut['icon'] as IconData,
                                        color: color,
                                        size: 27,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        shortcut['title'] as String,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF293B78),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Approval notices
                  ...dashboard.notices.map(
                    (notice) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: NoticeCard(
                        key: ValueKey('${notice.module}_${notice.text}'),
                        notice: notice,
                        onTap: () {
                          // Navigate to approval screens later.
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Today's class sessions returned by the API.
                  if (dashboard.sessions.isNotEmpty) ...[
                    const Text(
                      "Today's Classes",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF293B78),
                      ),
                    ),
                    const SizedBox(height: 12),

                    ...dashboard.sessions.map(
                      (session) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 1,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                session.className,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF293B78),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      '${session.startTime} - ${session.endTime}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.person_outline,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      session.teacherName,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      session.hallName,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Inside: ${session.inside}/${session.enrolled}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    session.status,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF526184),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Dynamically display dashboard sections returned by the API.
                  ...sectionOrder
                      .where(
                        (section) =>
                            dashboard.stats[section]?.isNotEmpty == true,
                      )
                      .map(
                        (section) => Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: DashboardSection(
                            title: section,
                            stats: dashboard.stats[section]!,
                          ),
                        ),
                      ),

                  // // Totals
                  // DashboardSection(
                  //   title: 'Totals',
                  //   stats: dashboard.stats['Totals'] ?? [],
                  // ),

                  // const SizedBox(height: 24),

                  // // Today
                  // DashboardSection(
                  //   title: 'Today',
                  //   stats: dashboard.stats['Today'] ?? [],
                  // ),

                  // const SizedBox(height: 24),

                  // // Attendance
                  // // DashboardSection(
                  // //   title: 'Attendance',
                  // //   stats: dashboard.stats['Attendance'] ?? [],
                  // // ),
                  // // const SizedBox(height: 24),

                  // // Money
                  // DashboardSection(
                  //   title: 'Money',
                  //   stats: dashboard.stats['Money'] ?? [],
                  // ),

                  // const SizedBox(height: 20),

                  // // Tutes
                  // DashboardSection(
                  //   title: 'Tutes',
                  //   stats: dashboard.stats['Tutes'] ?? [],
                  // ),

                  // const SizedBox(height: 20),

                  // finance
                  // DashboardSection(
                  //   title: 'Finance',
                  //   stats: dashboard.stats['Finance'] ?? [],
                  // ),
                ],
              ),
            ),

      // Fixed bottom navigation
      bottomNavigationBar: AppBottomNavBar(
        selectedIndex: 0,

        profilePhotoUrl: context.watch<ProfileProvider>().profile?.photoUrl,
        profilePhotoBytes: context.watch<ProfileProvider>().profilePhotoBytes,
        onTabSelected: (index) {
          if (index == 1) {
            final instituteProvider = context.read<SelectedInstituteProvider>();

            final profileProvider = context.read<ProfileProvider>();

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MultiProvider(
                  providers: [
                    ChangeNotifierProvider.value(value: instituteProvider),
                    ChangeNotifierProvider.value(value: profileProvider),
                  ],
                  child: ModulesScreen(userName: userName),
                ),
              ),
            );
          }

          // PROFILE TAB
          if (index == 2) {
            // Get the existing ProfileProvider.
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
