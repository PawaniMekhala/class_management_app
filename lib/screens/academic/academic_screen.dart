import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/academic_subject_provider.dart';
import '../../providers/master_subject_provider.dart';
import '../../providers/selected_institute_provider.dart';
import '../../widgets/buttons/register_fab.dart';
import '../../widgets/cards/academic_subject_tile.dart';
import 'subject_details_screen.dart';
import '../../providers/academic_course_provider.dart';
import 'courses_tab.dart';
import 'course_details_screen.dart';
import '../../providers/payment_plan_provider.dart';
import 'payment_plans_tab.dart';
import 'payment_plan_details_screen.dart';

class AcademicScreen extends StatefulWidget {
  const AcademicScreen({super.key});

  @override
  State<AcademicScreen> createState() => _AcademicScreenState();
}

class _AcademicScreenState extends State<AcademicScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchController = TextEditingController();
  int? _loadedInstituteId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final selectedProvider = context.read<SelectedInstituteProvider>();
    final instituteId = selectedProvider.selectedInstituteId;

    if (!selectedProvider.canViewModule('Academic')) {
      _loadedInstituteId = instituteId;
      return;
    }

    if (_loadedInstituteId != instituteId) {
      _loadedInstituteId = instituteId;
      _searchController.clear();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final permissions = context.read<SelectedInstituteProvider>();
        if (!permissions.canViewModule('Academic')) return;

        context.read<AcademicSubjectProvider>().loadSubjects(instituteId);
        context.read<MasterSubjectProvider>().loadMasterSubjects();
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openSubject({
    required int instituteId,
    String? subjectId,
  }) async {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Academic')) {
      return;
    }
    final selectedProvider = context.read<SelectedInstituteProvider>();

    final subjectProvider = context.read<AcademicSubjectProvider>();

    final masterSubjectProvider = context.read<MasterSubjectProvider>();

    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: selectedProvider,
            ),
            ChangeNotifierProvider<AcademicSubjectProvider>.value(
              value: subjectProvider,
            ),
            ChangeNotifierProvider<MasterSubjectProvider>.value(
              value: masterSubjectProvider,
            ),
          ],
          child: SubjectDetailsScreen(
            instituteId: instituteId,
            subjectId: subjectId,
          ),
        ),
      ),
    );

    if (!mounted) return;

    if (changed == true) {
      _searchController.clear();
      await context.read<AcademicSubjectProvider>().loadSubjects(instituteId);
    }
  }

  Widget _buildSubjectsTab() {
    return Consumer<AcademicSubjectProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: provider.searchSubjects,
                cursorColor: AppColors.primary,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.authHeading,
                ),
                decoration: InputDecoration(
                  hintText: 'Search subjects',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authIcon,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 19,
                    color: AppColors.authIcon,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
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
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ),
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.errorMessage != null
                  ? Center(child: Text(provider.errorMessage!))
                  : provider.subjects.isEmpty
                  ? const Center(child: Text('No subjects found'))
                  : RefreshIndicator(
                      onRefresh: () {
                        final instituteId = context
                            .read<SelectedInstituteProvider>()
                            .selectedInstituteId;
                        return provider.loadSubjects(instituteId);
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: provider.subjects.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          indent: 64,
                          color: AppColors.profileDivider,
                        ),
                        itemBuilder: (context, index) {
                          final subject = provider.subjects[index];

                          return AcademicSubjectTile(
                            subject: subject,
                            onTap: () {
                              final instituteId = context
                                  .read<SelectedInstituteProvider>()
                                  .selectedInstituteId;

                              _openSubject(
                                instituteId: instituteId,
                                subjectId: subject.id,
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

    final canViewAcademic = permissions.canViewModule('Academic');
    final canCreateAcademic = permissions.canCreateModule('Academic');
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        // automaticallyImplyLeading: false,
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: const Text(
          'Academic',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: !canViewAcademic
          ? const Center(
              child: Text(
                'You do not have permission to view academic information.',
              ),
            )
          : Column(
              children: [
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.authIcon,
                  indicatorColor: AppColors.primary,
                  indicatorSize: TabBarIndicatorSize.label,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(text: 'Subjects & modules'),
                    Tab(text: 'Courses'),
                    Tab(text: 'Payment plans'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildSubjectsTab(),
                      CoursesTab(
                        instituteId: context
                            .watch<SelectedInstituteProvider>()
                            .selectedInstituteId,
                      ),
                      PaymentPlansTab(
                        instituteId: context
                            .watch<SelectedInstituteProvider>()
                            .selectedInstituteId,
                      ),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: canViewAcademic && canCreateAcademic
          ? _tabController.index == 0
                ? RegisterFab(
                    label: 'New subject',
                    onPressed: () {
                      final instituteId = context
                          .read<SelectedInstituteProvider>()
                          .selectedInstituteId;

                      _openSubject(instituteId: instituteId);
                    },
                  )
                : _tabController.index == 1
                ? RegisterFab(
                    label: 'New course',
                    onPressed: () {
                      final instituteId = context
                          .read<SelectedInstituteProvider>()
                          .selectedInstituteId;

                      final selectedProvider = context
                          .read<SelectedInstituteProvider>();

                      final courseProvider = context
                          .read<AcademicCourseProvider>();

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MultiProvider(
                            providers: [
                              ChangeNotifierProvider<
                                SelectedInstituteProvider
                              >.value(value: selectedProvider),
                              ChangeNotifierProvider<
                                AcademicCourseProvider
                              >.value(value: courseProvider),
                            ],
                            child: CourseDetailsScreen(
                              instituteId: instituteId,
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : RegisterFab(
                    label: 'New plan',
                    onPressed: () {
                      final instituteId = context
                          .read<SelectedInstituteProvider>()
                          .selectedInstituteId;

                      final selectedProvider = context
                          .read<SelectedInstituteProvider>();

                      final paymentProvider = context
                          .read<PaymentPlanProvider>();

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MultiProvider(
                            providers: [
                              ChangeNotifierProvider<
                                SelectedInstituteProvider
                              >.value(value: selectedProvider),
                              ChangeNotifierProvider<PaymentPlanProvider>.value(
                                value: paymentProvider,
                              ),
                            ],
                            child: PaymentPlanDetailsScreen(
                              instituteId: instituteId,
                            ),
                          ),
                        ),
                      );
                    },
                  )
          : null,
    );
  }
}
