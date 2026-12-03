import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/student_provider.dart';
import '../../providers/selected_institute_provider.dart';
import '../../widgets/cards/student_list_tile.dart';
import '../../widgets/common/qr_scan_button.dart';
import 'student_details_screen.dart';
import 'find_student_screen.dart';
import '../../providers/student_profile_request_provider.dart';
import 'student_profile_requests_tab.dart';
import '../../widgets/buttons/register_fab.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int? _loadedInstituteId;
  final TextEditingController _searchController = TextEditingController();
  final StudentProfileRequestProvider _profileRequestProvider =
      StudentProfileRequestProvider();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canViewModule('Students')) return;

    final instituteId = permissions.selectedInstituteId;

    if (_loadedInstituteId != instituteId) {
      _loadedInstituteId = instituteId;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        // Load student data
        context.read<StudentProvider>().loadStudents(instituteId);

        // Load profile requests
        _profileRequestProvider.loadRequests(instituteId);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    _profileRequestProvider.dispose();
    super.dispose();
  }

  Widget _buildStudentsTab() {
    return Consumer<StudentProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: TextField(
                controller: _searchController,

                onChanged: provider.searchStudents,

                onSubmitted: provider.searchStudents,

                textInputAction: TextInputAction.search,

                style: const TextStyle(
                  color: AppColors.authHeading,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),

                cursorColor: AppColors.primary,

                decoration: InputDecoration(
                  hintText: 'Search name, QRcode, student no., mobile',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authIcon,
                  ),

                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.authIcon,
                    size: 19,
                  ),

                  suffixIcon: QrScanButton(
                    scannerTitle: 'Scan Student QR',

                    onScanned: (code) {
                      _searchController.text = code;

                      _searchController.selection = TextSelection.collapsed(
                        offset: code.length,
                      );

                      provider.searchStudents(code);
                    },
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 12,
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.profileDivider,
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.profileDivider,
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.errorMessage != null
                  ? Center(child: Text(provider.errorMessage!))
                  : provider.students.isEmpty
                  ? const Center(child: Text('No students found'))
                  : RefreshIndicator(
                      onRefresh: () {
                        final instituteId = context
                            .read<SelectedInstituteProvider>()
                            .selectedInstituteId;

                        return provider.loadStudents(instituteId);
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: provider.students.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          indent: 55,
                          color: AppColors.profileDivider,
                        ),
                        itemBuilder: (context, index) {
                          final student = provider.students[index];

                          return StudentListTile(
                            student: student,
                            onTap: () {
                              final selectedInstituteProvider = context
                                  .read<SelectedInstituteProvider>();

                              final instituteId =
                                  selectedInstituteProvider.selectedInstituteId;

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ChangeNotifierProvider<
                                        SelectedInstituteProvider
                                      >.value(
                                        value: selectedInstituteProvider,
                                        child: StudentDetailsScreen(
                                          student: student,
                                          instituteId: instituteId,
                                        ),
                                      ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewStudents = permissions.canViewModule('Students');
    final canCreateStudents = permissions.canCreateModule('Students');

    return Scaffold(
      backgroundColor: AppColors.profileBackground,

      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        // automaticallyImplyLeading: false,
        title: const Text(
          'Students',
          style: TextStyle(
            // color: AppColors.authHeading,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: !canViewStudents
          ? const Center(
              child: Text('You do not have permission to view students.'),
            )
          : Column(
              children: [
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.authIcon,
                  indicatorColor: AppColors.primary,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(text: 'Students'),
                    Tab(text: 'Profile requests'),
                  ],
                ),

                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildStudentsTab(),

                      // Student profile requests
                      ChangeNotifierProvider.value(
                        value: _profileRequestProvider,
                        child: const StudentProfileRequestsTab(),
                      ),
                    ],
                  ),
                ),
              ],
            ),

      floatingActionButton: AnimatedBuilder(
        animation: _tabController,
        builder: (context, child) {
          if (_tabController.index != 0 || !canCreateStudents) {
            return const SizedBox.shrink();
          }

          return RegisterFab(
            label: 'Register student',
            onPressed: () async {
              final instituteId = context
                  .read<SelectedInstituteProvider>()
                  .selectedInstituteId;

              final created = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (_) => FindStudentScreen(instituteId: instituteId),
                ),
              );

              if (!context.mounted) return;

              if (created == true) {
                await context.read<StudentProvider>().loadStudents(instituteId);
              }
            },
          );
        },
      ),
    );
  }
}
