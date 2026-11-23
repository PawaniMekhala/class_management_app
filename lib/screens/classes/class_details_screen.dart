import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/class_model.dart';
import '../../providers/class_provider.dart';
import '../../providers/class_detail_provider.dart';
import '../../providers/enrollment_provider.dart';
import '../enrollment/enroll_student_screen.dart';
import '../../core/services/class_api_service.dart';
import '../../core/services/teacher_service.dart';
import '../../models/teacher_model.dart';

class ClassDetailsScreen extends StatefulWidget {
  final InstituteClass item;
  final String classId;

  const ClassDetailsScreen({
    super.key,
    required this.classId,
    required this.item,
  });

  @override
  State<ClassDetailsScreen> createState() => _ClassDetailsScreenState();
}

class _ClassDetailsScreenState extends State<ClassDetailsScreen> {
  late InstituteClass _currentClass;

  @override
  void initState() {
    super.initState();
    _currentClass = widget.item;
  }

  String _formatTime(String value) {
    final parts = value.split(':');
    final hour = int.parse(parts[0]);
    return '${hour % 12 == 0 ? 12 : hour % 12}:${parts[1]} '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _openEnrollment() async {
    final classProvider = context.read<ClassProvider>();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => EnrollmentProvider(),
          child: EnrollStudentScreen(
            instituteId: _currentClass.instituteId,
            classId: _currentClass.id,
          ),
        ),
      ),
    );

    if (!mounted || result != true) return;

    await classProvider.loadClasses(_currentClass.instituteId);

    if (!mounted) return;

    for (final updated in classProvider.allClasses) {
      if (updated.id == _currentClass.id) {
        setState(() {
          _currentClass = updated;
        });
        break;
      }
    }
  }

  Future<void> _assignTeacher() async {
    try {
      final teachers = await TeacherService().getTeachers(
        _currentClass.instituteId,
      );

      if (!mounted) return;

      if (teachers.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No teachers available.')));
        return;
      }

      TeacherModel? selectedTeacher;
      bool isPrimary = false;

      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Assign Teacher'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<TeacherModel>(
                      initialValue: selectedTeacher,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select teacher',
                        border: OutlineInputBorder(),
                      ),
                      items: teachers.map((teacher) {
                        return DropdownMenuItem<TeacherModel>(
                          value: teacher,
                          child: Text(teacher.name),
                        );
                      }).toList(),
                      onChanged: (teacher) {
                        setDialogState(() {
                          selectedTeacher = teacher;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Primary teacher'),
                      value: isPrimary,
                      onChanged: (value) {
                        setDialogState(() {
                          isPrimary = value ?? false;
                        });
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: selectedTeacher == null
                        ? null
                        : () {
                            Navigator.pop(dialogContext, {
                              'teacher': selectedTeacher,
                              'isPrimary': isPrimary,
                            });
                          },
                    child: const Text('Assign'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result == null || !mounted) return;

      final teacher = result['teacher'] as TeacherModel;

      final apiClassId = _currentClass.apiId;

      if (apiClassId == null || apiClassId.isEmpty) {
        throw Exception('Backend class ID is missing.');
      }

      await ClassApiService().assignTeacher(
        classId: apiClassId,
        teacherId: teacher.teacherId,
        isPrimary: result['isPrimary'] as bool,
      );

      if (!mounted) return;

      await context.read<ClassDetailProvider>().loadClass(apiClassId);

      // await ClassApiService().assignTeacher(
      //   classId: widget.classId,
      //   teacherId: teacher.teacherId,
      //   isPrimary: result['isPrimary'] as bool,
      // );

      // if (!mounted) return;

      // await context.read<ClassDetailProvider>().loadClass(widget.classId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teacher assigned successfully.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to assign teacher: $e')));
    }
  }

  Future<void> _removeTeacher({
    required String teacherId,
    required String teacherName,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Teacher'),
        content: Text(
          'Are you sure you want to remove $teacherName from this class?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      final apiClassId = _currentClass.apiId;

      if (apiClassId == null || apiClassId.isEmpty) {
        throw Exception('Backend class ID is missing.');
      }

      await ClassApiService().removeTeacher(
        classId: apiClassId,
        teacherId: teacherId,
      );

      if (!mounted) return;

      await context.read<ClassDetailProvider>().loadClass(apiClassId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$teacherName removed successfully.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to remove teacher: $e')));
    }
  }

  Widget _sectionTitle(String title, {String? action, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.authHeading,
              ),
            ),
          ),
          if (action != null) TextButton(onPressed: onTap, child: Text(action)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detailProvider = context.watch<ClassDetailProvider>();

    final apiClass = detailProvider.classDetail;

    debugPrint("DETAIL PROVIDER DATA: ${detailProvider.classDetail?.name}");

    if (detailProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (detailProvider.error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(detailProvider.error!)),
      );
    }

    final sessions = context.read<ClassProvider>().upcomingSessions(
      _currentClass,
    );
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    debugPrint("DETAIL SCREEN DATA: ${apiClass?.name}");

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: Text(
          apiClass?.name ?? _currentClass.name,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              // TO DO: Open Edit Class screen.
            },
          ),
          PopupMenuButton<String>(
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'history', child: Text('Class history')),
              PopupMenuItem(value: 'status', child: Text('Change status')),
            ],
            onSelected: (_) {
              // TO   DO: Connect class management actions.
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(15, 15, 15, 35),
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        apiClass?.classCode ?? _currentClass.code,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.authHeading,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(apiClass?.status ?? _currentClass.status),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                Text(
                  '${apiClass?.subjectName ?? _currentClass.subject} · '
                  '${apiClass?.gradeName ?? _currentClass.grade}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.authHeading,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${_currentClass.enrolledCount} / ${_currentClass.maxStudents} students',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 5),
                LinearProgressIndicator(
                  value: _currentClass.maxStudents == 0
                      ? 0
                      : (_currentClass.enrolledCount /
                                _currentClass.maxStudents)
                            .clamp(0.0, 1.0),
                  backgroundColor: AppColors.moduleIconBackground,
                  color: AppColors.primary,
                  minHeight: 4,
                ),
                const SizedBox(height: 12),
                Text(
                  'From ${_formatDate(_currentClass.startDate)}',
                  style: const TextStyle(fontSize: 11),
                ),
                Text(
                  'Payment plan: ${_currentClass.paymentPlanName}',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),

          _sectionTitle(
            'Students (${_currentClass.students.length})',
            action: '+ Enroll',
            onTap: _openEnrollment,
          ),

          for (final student in _currentClass.students)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.moduleIconBackground,
                child: Icon(Icons.person_outline, color: AppColors.authHeading),
              ),
              title: Text(student.name, style: const TextStyle(fontSize: 12)),
              subtitle: Text(
                '${student.studentCode} · ${student.paymentPlan}',
                style: const TextStyle(fontSize: 10),
              ),
              trailing:
                  student.outstandingAmount != null &&
                      student.outstandingAmount! > 0
                  ? Text(
                      'Rs. ${student.outstandingAmount!.toStringAsFixed(0)}',
                      style: const TextStyle(color: Colors.red, fontSize: 11),
                    )
                  : const Icon(Icons.check, color: Colors.green, size: 17),
            ),

          _sectionTitle('Weekly schedule'),

          for (final slot in _currentClass.slots)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.moduleIconBackground,
                child: Text(
                  weekdays[slot.weekday - 1],
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              title: Text(
                '${_formatTime(slot.startTime)} – ${_formatTime(slot.endTime)}',
                style: const TextStyle(fontSize: 12),
              ),
              subtitle: Text(slot.hallName),
              trailing: TextButton(
                onPressed: () {
                  // TO DO: Open Change Hall dialog.
                },
                child: const Text('Change hall'),
              ),
            ),

          _sectionTitle('Teachers', action: '+ Assign', onTap: _assignTeacher),

          if (apiClass?.teachers.isNotEmpty == true)
            for (final teacher in apiClass!.teachers)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.moduleIconBackground,
                  child: Icon(Icons.person_outline, size: 18),
                ),
                title: Text(teacher.fullName),
                subtitle: Text(
                  teacher.isPrimary ? 'Primary teacher' : 'Assistant Teacher',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, color: AppColors.primary),
                  onPressed: () {
                    _removeTeacher(
                      teacherId: teacher.teacherId,
                      teacherName: teacher.fullName,
                    );
                  },
                ),
              )
          else
            for (final teacher in _currentClass.teachers)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.moduleIconBackground,
                  child: Icon(Icons.person_outline, size: 18),
                ),
                title: Text(teacher.name),
                subtitle: Text(teacher.role),
                trailing: IconButton(
                  icon: const Icon(Icons.close, color: AppColors.primary),
                  onPressed: () {
                    // Teacher removal will be connected separately.
                  },
                ),
              ),

          // for (final teacher in _currentClass.teachers)
          //   ListTile(
          //     contentPadding: EdgeInsets.zero,
          //     leading: const CircleAvatar(
          //       backgroundColor: AppColors.moduleIconBackground,
          //       child: Icon(Icons.person_outline, size: 18),
          //     ),
          //     title: Text(teacher.name),
          //     subtitle: Text(teacher.role),
          //     trailing: IconButton(
          //       icon: const Icon(Icons.close, color: AppColors.primary),
          //       onPressed: () {
          //         // TO DO: Confirm teacher removal and update backend.
          //       },
          //     ),
          //   ),
          _sectionTitle('Next 4 weeks (${sessions.length} sessions)'),

          if (sessions.isEmpty)
            const Text(
              'No upcoming sessions.',
              style: TextStyle(color: AppColors.authIcon),
            ),

          for (final session in sessions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
              ),
              title: Text(
                '${_formatDate(session.date)} · '
                '${_formatTime(session.startTime)} – ${_formatTime(session.endTime)}',
                style: const TextStyle(fontSize: 11),
              ),
              subtitle: Text(
                session.hallName,
                style: const TextStyle(fontSize: 10),
              ),
            ),
        ],
      ),
    );
  }
}
