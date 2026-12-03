import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/mappers/class_mapper.dart';
import '../../models/class_api_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/class_detail_provider.dart';
import '../../providers/selected_institute_provider.dart';
import '../../widgets/buttons/register_fab.dart';
import 'class_details_screen.dart';
import 'class_form_screen.dart';
import 'class_timetable_tab.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  int? _loadedInstituteId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final id = context.watch<SelectedInstituteProvider>().selectedInstituteId;

    if (_loadedInstituteId != id) {
      _loadedInstituteId = id;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final provider = context.read<ClassProvider>();
        provider.loadClasses(id);
        provider.loadApiClasses();
      });
    }
  }

  Future<void> _openDetails(ClassApiModel apiItem) async {
    final selectedInstituteProvider = context.read<SelectedInstituteProvider>();
    final classProvider = context.read<ClassProvider>();

    final legacyItem = ClassMapper.fromApi(apiItem);

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: selectedInstituteProvider,
            ),
            ChangeNotifierProvider<ClassProvider>.value(value: classProvider),
            ChangeNotifierProvider(
              create: (_) => ClassDetailProvider()..loadClass(apiItem.id),
            ),
          ],
          child: ClassDetailsScreen(classId: apiItem.id, item: legacyItem),
        ),
      ),
    );

    if (!mounted || result != true) return;

    // Refresh the Classes list
    await classProvider.loadApiClasses();
  }

  Future<void> _newClass() async {
    final selectedInstituteProvider = context.read<SelectedInstituteProvider>();

    if (!selectedInstituteProvider.canCreateModule('Classes')) {
      return;
    }

    final id = selectedInstituteProvider.selectedInstituteId;
    final classProvider = context.read<ClassProvider>();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: selectedInstituteProvider,
            ),
            ChangeNotifierProvider<ClassProvider>.value(value: classProvider),
          ],
          child: ClassFormScreen(instituteId: id),
        ),
      ),
    );

    if (!mounted) return;

    if (result == true) {
      await classProvider.loadApiClasses();
    }
  }

  String _time(String value) {
    final parts = value.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];

    return '${hour % 12 == 0 ? 12 : hour % 12}:$minute '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  String _schedule(ClassApiModel item) {
    if (item.schedules.isEmpty) return 'No weekly schedule';

    return item.schedules
        .map((schedule) {
          final day = schedule.dayOfWeek;
          return '$day ${_time(schedule.startTime)} – '
              '${_time(schedule.endTime)}';
        })
        .join(', ');
  }

  Widget _classesTab() {
    return Consumer<ClassProvider>(
      builder: (context, provider, _) {
        final search = _searchQuery.trim().toLowerCase();

        final classes = provider.apiClasses.where((item) {
          return item.name.toLowerCase().contains(search) ||
              item.classCode.toLowerCase().contains(search) ||
              item.subjectName.toLowerCase().contains(search) ||
              item.gradeName.toLowerCase().contains(search) ||
              item.teachers.any(
                (teacher) => teacher.fullName.toLowerCase().contains(search),
              );
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.authHeading,
                ),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: 'Search class, code, subject',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authIcon,
                  ),
                  prefixIcon: const Icon(Icons.search, size: 19),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: provider.isApiLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.apiErrorMessage != null
                  ? Center(child: Text(provider.apiErrorMessage!))
                  : classes.isEmpty
                  ? const Center(child: Text('No classes found'))
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 95),
                      itemCount: classes.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        color: AppColors.profileDivider,
                      ),
                      itemBuilder: (context, index) {
                        final item = classes[index];

                        return InkWell(
                          onTap: () => _openDetails(item),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 11,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 19,
                                  backgroundColor:
                                      AppColors.moduleIconBackground,
                                  child: Text(
                                    item.subjectName.isEmpty
                                        ? 'C'
                                        : item.subjectName[0],
                                    style: const TextStyle(
                                      color: AppColors.authHeading,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.authHeading,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${item.classCode} · '
                                        '${item.gradeName} · '
                                        '${item.teachers.isEmpty ? 'Unassigned' : item.teachers.first.fullName}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.authIcon,
                                        ),
                                      ),
                                      Text(
                                        _schedule(item),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.authHeading,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${item.enrolledCount}/${item.maxStudents}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.authIcon,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();
    final canViewClasses = permissions.canViewModule('Classes');
    final canCreateClasses = permissions.canCreateModule('Classes');

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: const Text(
          'Classes',
          style: TextStyle(
            color: AppColors.authHeading,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: !canViewClasses
          ? const Center(
              child: Text('You do not have permission to view classes.'),
            )
          : Column(
              children: [
                TabBar(
                  controller: _tabs,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.authIcon,
                  indicatorColor: AppColors.primary,
                  tabs: const [
                    Tab(text: 'Classes'),
                    Tab(text: 'Timetable'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [_classesTab(), const ClassTimetableTab()],
                  ),
                ),
              ],
            ),
      floatingActionButton:
          canViewClasses && canCreateClasses && _tabs.index == 0
          ? RegisterFab(label: 'New class', onPressed: _newClass)
          : null,
    );
  }
}
