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
import 'class_form_screen.dart';
import '../../core/services/hall_service.dart';
import '../../models/hall_model.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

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
  List<Map<String, dynamic>> _sessions = [];
  bool _isSessionsLoading = false;
  String? _sessionsError;

  @override
  void initState() {
    super.initState();
    _currentClass = widget.item;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _loadSessions();

      final apiClassId = widget.classId.trim();

      if (apiClassId.isNotEmpty) {
        final provider = context.read<ClassDetailProvider>();

        provider.loadClass(apiClassId);

        provider.loadClassEnrollments(
          instituteId: _currentClass.instituteId,
          classId: apiClassId,
        );
      }
    });
  }

  Future<void> _openEditClass() async {
    final apiClassId = widget.classId.trim();

    if (apiClassId.isEmpty) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Backend class ID is missing.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Missing Class ID',
        message: 'Backend class ID is missing.',
        type: AppMessageType.error,
      );
      return;
    }

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ClassFormScreen(
          instituteId: _currentClass.instituteId,
          classId: apiClassId,
        ),
      ),
    );

    if (!mounted || result != true) return;

    try {
      await context.read<ClassProvider>().loadClasses(
        _currentClass.instituteId,
      );

      if (!mounted) return;

      final updatedClass = context.read<ClassProvider>().allClasses.where(
        (item) => item.apiId == apiClassId,
      );

      if (updatedClass.isNotEmpty) {
        setState(() {
          _currentClass = updatedClass.first;
        });
      }

      await context.read<ClassDetailProvider>().loadClass(apiClassId);
    } catch (error) {
      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Unable to refresh class details: $error')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Refresh Failed',
        message: 'Unable to refresh class details.',
        type: AppMessageType.error,
      );
    }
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

  String _formatApiDate(String value) {
    final parsed = DateTime.tryParse(value);

    if (parsed != null) {
      return _formatDate(parsed);
    }

    return value;
  }

  String _formatApiTime(String value) {
    final parts = value.split(':');

    if (parts.length < 2) return value;

    final hour = int.tryParse(parts[0]);
    if (hour == null) return value;

    return '${hour % 12 == 0 ? 12 : hour % 12}:${parts[1]} '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  Future<void> _loadSessions() async {
    final apiClassId = widget.classId.trim();

    if (apiClassId.isEmpty) {
      setState(() {
        _sessionsError = 'Backend class ID is missing.';
        _isSessionsLoading = false;
      });
      return;
    }

    setState(() {
      _isSessionsLoading = true;
      _sessionsError = null;
    });

    try {
      final today = DateTime.now();
      final endDate = today.add(const Duration(days: 28));

      String formatQueryDate(DateTime date) {
        return '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}';
      }

      final result = await ClassApiService().getSessions(
        from: formatQueryDate(today),
        to: formatQueryDate(endDate),
        classId: apiClassId,
      );

      if (!mounted) return;

      setState(() {
        _sessions = result;
        _isSessionsLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _sessionsError = error.toString();
        _isSessionsLoading = false;
      });
    }
  }

  Future<void> _moveSession(Map<String, dynamic> session) async {
    final sessionId = session['id']?.toString();

    if (sessionId == null || sessionId.isEmpty) {
      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(const SnackBar(content: Text('Session ID is missing.')));
      AppMessageDialog.show(
        context,
        title: 'Missing Session',
        message: 'Session ID is missing.',
        type: AppMessageType.error,
      );
      return;
    }

    try {
      final halls = await ClassApiService().getSessionAvailableHalls(
        sessionId: sessionId,
      );

      if (!mounted) return;

      if (halls.isEmpty) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(content: Text('No halls were returned by the API.')),
        // );
        AppMessageDialog.show(
          context,
          title: 'No Halls Available',
          message: 'No halls were returned by the API.',
          type: AppMessageType.info,
        );
        return;
      }

      String? selectedHallId;
      final reasonController = TextEditingController();

      final result = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Move Session'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select an available hall:'),
                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        initialValue: selectedHallId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Available halls',
                          border: OutlineInputBorder(),
                        ),
                        items: halls
                            .where(
                              (hall) =>
                                  hall['isAvailable'] == true &&
                                  (hall['hallId']?.toString().isNotEmpty ??
                                      false),
                            )
                            .map((hall) {
                              final hallId = hall['hallId'].toString();
                              final hallName =
                                  hall['name']?.toString() ?? 'Unnamed hall';

                              return DropdownMenuItem<String>(
                                value: hallId,
                                child: Text(
                                  '$hallName · Capacity: ${hall['seatingCapacity'] ?? 'Unknown'}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            })
                            .toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedHallId = value;
                          });
                        },
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Unavailable halls',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),

                      ...halls.where((hall) => hall['isAvailable'] != true).map(
                        (hall) {
                          final hallName =
                              hall['name']?.toString() ?? 'Unnamed hall';
                          final reason =
                              hall['reason']?.toString() ?? 'Not available';

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.block,
                              color: Colors.red,
                              size: 20,
                            ),
                            title: Text(
                              hallName,
                              style: const TextStyle(fontSize: 12),
                            ),
                            subtitle: Text(
                              reason,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.red,
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 12),
                      TextField(
                        controller: reasonController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Reason for moving',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: selectedHallId == null
                        ? null
                        : () {
                            Navigator.pop(dialogContext, {
                              'hallId': selectedHallId!,
                              'reason': reasonController.text.trim(),
                            });
                          },
                    child: const Text('Move Session'),
                  ),
                ],
              );
            },
          );
        },
      );

      reasonController.dispose();

      if (result == null || !mounted) return;

      if (result['reason']!.isEmpty) {
        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(const SnackBar(content: Text('Please enter a reason.')));
        AppMessageDialog.show(
          context,
          title: 'Reason Required',
          message: 'Please enter a reason.',
          type: AppMessageType.info,
        );
        return;
      }

      await ClassApiService().moveSession(
        sessionId: sessionId,
        hallId: result['hallId']!,
        reason: result['reason']!,
      );

      if (!mounted) return;

      await _loadSessions();

      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Session moved successfully.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Session moved successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(SnackBar(content: Text('Unable to move session: $error')));
      AppMessageDialog.show(
        context,
        title: 'Move Failed',
        message: 'Unable to move session.',
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _cancelSession(Map<String, dynamic> session) async {
    final sessionId = session['id']?.toString();

    if (sessionId == null || sessionId.isEmpty) {
      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(const SnackBar(content: Text('Session ID is missing.')));
      AppMessageDialog.show(
        context,
        title: 'Missing Session',
        message: 'Session ID is missing.',
        type: AppMessageType.error,
      );
      return;
    }

    final reasonController = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Session'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to cancel this session?'),
            const SizedBox(height: 15),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Cancellation reason',
                hintText: 'Enter reason for cancellation',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Back'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, reasonController.text.trim());
            },
            child: const Text('Cancel Session'),
          ),
        ],
      ),
    );

    reasonController.dispose();

    if (result == null || !mounted) return;

    if (result.isEmpty) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Please enter a cancellation reason.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Cancellation Reason Required',
        message: 'Please enter a cancellation reason.',
        type: AppMessageType.info,
      );
      return;
    }

    try {
      await ClassApiService().cancelSession(
        sessionId: sessionId,
        reason: result,
      );

      if (!mounted) return;

      await _loadSessions();

      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Session cancelled successfully.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Session cancelled successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Unable to cancel session: $error')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Session Cancel Failed',
        message: 'Unable to cancel session',
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _changeScheduleHall({
    required String scheduleId,
    required String currentHallId,
  }) async {
    final apiClassId = widget.classId.trim();

    if (apiClassId.isEmpty || scheduleId.isEmpty) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Class ID or schedule ID is missing.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Missing Class ID or schedule ID',
        message: 'Class ID or schedule ID is missing.',
        type: AppMessageType.error,
      );
      return;
    }

    final reasonController = TextEditingController();

    try {
      final halls = await HallService().getHalls(_currentClass.instituteId);

      if (!mounted) return;

      final availableHalls = halls
          .where(
            (hall) =>
                hall.status.toLowerCase() == 'active' &&
                hall.id != currentHallId,
          )
          .toList();

      if (availableHalls.isEmpty) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(content: Text('No other active halls are available.')),
        // );

        return;
      }

      HallModel? selectedHall;

      final result = await showDialog<Map<String, String>>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Change Schedule Hall'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Select a new hall:'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<HallModel>(
                        initialValue: selectedHall,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Available halls',
                          border: OutlineInputBorder(),
                        ),
                        items: availableHalls.map((hall) {
                          return DropdownMenuItem<HallModel>(
                            value: hall,
                            child: Text(
                              '${hall.name} · Capacity: ${hall.capacity}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedHall = value;
                          });
                        },
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: reasonController,
                        maxLines: 3,
                        onChanged: (_) => setDialogState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Reason for changing hall',
                          hintText: 'Enter the reason',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed:
                        selectedHall == null ||
                            reasonController.text.trim().isEmpty
                        ? null
                        : () {
                            Navigator.pop(dialogContext, {
                              'hallId': selectedHall!.id,
                              'reason': reasonController.text.trim(),
                            });
                          },
                    child: const Text('Change Hall'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (result == null || !mounted) return;

      await ClassApiService().moveClassHall(
        classId: apiClassId,
        scheduleId: scheduleId,
        hallId: result['hallId']!,
        reason: result['reason']!,
      );

      if (!mounted) return;

      await context.read<ClassDetailProvider>().loadClass(apiClassId);

      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Schedule hall changed successfully.',
        type: AppMessageType.success,
      );
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Schedule hall changed successfully.')),
      // );
    } catch (error) {
      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Unable to change schedule hall: $error')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Change Hall Failed',
        message: 'Unable to change schedule hall: $error',
        type: AppMessageType.error,
      );
    } finally {
      reasonController.dispose();
    }
  }

  Future<void> _openEnrollment() async {
    final apiClassId = widget.classId.trim();

    if (apiClassId.isEmpty) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(
      //     content: Text('Unable to open enrollment: class API ID is missing.'),
      //   ),
      // );
      AppMessageDialog.show(
        context,
        title: 'Enrollment Failed',
        message: 'Unable to open enrollment: class API ID is missing.',
        type: AppMessageType.error,
      );
      return;
    }

    final classProvider = context.read<ClassProvider>();

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => EnrollmentProvider(),
          child: EnrollStudentScreen(
            instituteId: _currentClass.instituteId,
            apiClassId: apiClassId,
          ),
        ),
      ),
    );

    if (!mounted || result != true) return;

    await classProvider.loadClasses(_currentClass.instituteId);

    if (!mounted) return;

    final detailProvider = context.read<ClassDetailProvider>();

    await detailProvider.loadClass(apiClassId);

    if (!mounted) return;

    await detailProvider.loadClassEnrollments(
      instituteId: _currentClass.instituteId,
      classId: apiClassId,
    );

    if (!mounted) return;

    for (final updated in classProvider.allClasses) {
      if (updated.apiId == apiClassId) {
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
        // ScaffoldMessenger.of(
        //   context,
        // ).showSnackBar(const SnackBar(content: Text('No teachers available.')));
        AppMessageDialog.show(
          context,
          title: 'No Teachers Available',
          message: 'No teachers are available to assign.',
          type: AppMessageType.info,
        );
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

      final apiClassId = widget.classId.trim();

      if (apiClassId.isEmpty) {
        throw Exception('Backend class ID is missing.');
      }

      await ClassApiService().assignTeacher(
        classId: apiClassId,
        teacherId: teacher.teacherId,
        isPrimary: result['isPrimary'] as bool,
      );

      if (!mounted) return;

      await context.read<ClassDetailProvider>().loadClass(apiClassId);

      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Teacher assigned successfully.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Teacher assigned successfully.',
        type: AppMessageType.success,
      );
    } catch (e) {
      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Assignment Failed',
        message: 'Unable to assign teacher: $e',
        type: AppMessageType.error,
      );
      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(SnackBar(content: Text('Unable to assign teacher: $e')));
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

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('$teacherName removed successfully.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Success',
        message: '$teacherName removed successfully.',
        type: AppMessageType.success,
      );
    } catch (e) {
      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Remove Teacher Failed',
        message: 'Unable to remove teacher: $e',
        type: AppMessageType.error,
      );
      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(SnackBar(content: Text('Unable to remove teacher: $e')));
    }
  }

  Future<void> _changeClassStatus() async {
    const statuses = ['Active', 'Completed', 'Cancelled'];

    String selectedStatus =
        statuses.contains(
          (_currentClass.status).toLowerCase() == 'active'
              ? 'Active'
              : (_currentClass.status).toLowerCase() == 'completed'
              ? 'Completed'
              : 'Cancelled',
        )
        ? (_currentClass.status[0].toUpperCase() +
              _currentClass.status.substring(1).toLowerCase())
        : 'Active';

    final reasonController = TextEditingController();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Change Class Status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: statuses.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedStatus = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: reasonController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Reason',
                      hintText: 'Enter reason for changing status',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, {
                      'status': selectedStatus,
                      'reason': reasonController.text.trim(),
                    });
                  },
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );

    reasonController.dispose();

    if (result == null || !mounted) return;

    if (result['reason']!.isEmpty) {
      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(const SnackBar(content: Text('Please enter a reason.')));
      AppMessageDialog.show(
        context,
        title: 'Reason Required',
        message: 'Please enter a reason.',
        type: AppMessageType.info,
      );
      return;
    }

    try {
      final apiClassId = _currentClass.apiId;

      if (apiClassId == null || apiClassId.isEmpty) {
        throw Exception('Backend class ID is missing.');
      }

      await ClassApiService().setClassStatus(
        classId: apiClassId,
        status: result['status']!,
        reason: result['reason']!,
      );

      if (!mounted) return;

      await context.read<ClassProvider>().loadClasses(
        _currentClass.instituteId,
      );

      if (!mounted) return;

      final updatedClasses = context.read<ClassProvider>().allClasses.where(
        (item) => item.apiId == apiClassId,
      );

      if (updatedClasses.isNotEmpty) {
        setState(() {
          _currentClass = updatedClasses.first;
        });
      }

      await context.read<ClassDetailProvider>().loadClass(apiClassId);

      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Class status updated successfully.')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Class status updated successfully.',
        type: AppMessageType.success,
      );
    } catch (error) {
      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text('Unable to update class status: $error')),
      // );
      AppMessageDialog.show(
        context,
        title: 'Status Update Failed',
        message: 'Unable to update class status: $error',
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _deleteClass() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text(
          'Are you sure you want to delete "${_currentClass.name}"? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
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

      await ClassApiService().deleteClass(apiClassId);

      if (!mounted) return;

      await context.read<ClassProvider>().loadClasses(
        _currentClass.instituteId,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      AppMessageDialog.show(
        context,
        title: 'Delete Failed',
        message: 'Unable to delete class: $error',
        type: AppMessageType.error,
      );
      // ScaffoldMessenger.of(
      //   context,
      // ).showSnackBar(SnackBar(content: Text('Unable to delete class: $error')));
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
            onPressed: _openEditClass,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Delete Class',
            onPressed: _deleteClass,
          ),
          PopupMenuButton<String>(
            itemBuilder: (_) => const [
              // PopupMenuItem(value: 'history', child: Text('Class history')),
              PopupMenuItem(value: 'status', child: Text('Change status')),
            ],
            onSelected: (value) {
              if (value == 'status') {
                _changeClassStatus();
              }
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
                  '${apiClass?.enrolledCount ?? detailProvider.enrolledCount} / '
                  '${apiClass?.maxStudents ?? _currentClass.maxStudents} students',
                  style: const TextStyle(fontSize: 12),
                ),

                const SizedBox(height: 5),

                LinearProgressIndicator(
                  value:
                      (apiClass?.maxStudents ?? _currentClass.maxStudents) == 0
                      ? 0
                      : ((apiClass?.enrolledCount ??
                                    detailProvider.enrolledCount) /
                                (apiClass?.maxStudents ??
                                    _currentClass.maxStudents))
                            .clamp(0.0, 1.0),
                  backgroundColor: AppColors.moduleIconBackground,
                  color: AppColors.primary,
                  minHeight: 4,
                ),

                const SizedBox(height: 12),

                Text(
                  'From ${apiClass != null ? _formatApiDate(apiClass.startDate) : _formatDate(_currentClass.startDate)}',
                  style: const TextStyle(fontSize: 11),
                ),

                Text(
                  'Payment plan: ${apiClass?.paymentPlanName ?? _currentClass.paymentPlanName}',
                  style: const TextStyle(fontSize: 11),
                ),

                if (apiClass?.description.isNotEmpty == true) ...[
                  const SizedBox(height: 8),
                  Text(
                    apiClass!.description,
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ],
            ),
          ),

          _sectionTitle(
            'Students (${detailProvider.enrolledCount})',
            action: '+ Enroll',
            onTap: _openEnrollment,
          ),

          if (detailProvider.isEnrollmentsLoading)
            const Center(child: CircularProgressIndicator())
          else if (detailProvider.enrollmentError != null)
            Text(
              'Unable to load students: ${detailProvider.enrollmentError}',
              style: const TextStyle(color: Colors.red, fontSize: 12),
            )
          else if (detailProvider.enrollments.isEmpty)
            const Text(
              'No enrollment records found.',
              style: TextStyle(fontSize: 12, color: AppColors.authIcon),
            )
          else
            for (final enrollment in detailProvider.enrollments)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.moduleIconBackground,
                  child: Icon(
                    Icons.person_outline,
                    color: AppColors.authHeading,
                  ),
                ),
                title: Text(
                  enrollment.studentName,
                  style: const TextStyle(fontSize: 12),
                ),
                subtitle: Text(
                  '${enrollment.studentCode} · '
                  '${enrollment.paymentPlanName}\n'
                  'Status: ${enrollment.status}',
                  style: const TextStyle(fontSize: 10),
                ),
                isThreeLine: true,
                trailing: enrollment.balance > 0
                    ? Text(
                        'Rs. ${enrollment.balance.toStringAsFixed(0)}',
                        style: const TextStyle(color: Colors.red, fontSize: 11),
                      )
                    : const Icon(Icons.check, color: Colors.green, size: 17),
              ),

          _sectionTitle('Weekly schedule'),

          if (apiClass == null)
            const Text(
              'Loading weekly schedule...',
              style: TextStyle(fontSize: 12, color: AppColors.authIcon),
            )
          else if (apiClass.schedules.isEmpty)
            const Text(
              'No weekly schedules available.',
              style: TextStyle(fontSize: 12, color: AppColors.authIcon),
            )
          else
            for (final slot in apiClass.schedules)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.moduleIconBackground,
                  child: Text(
                    slot.dayOfWeek.length >= 3
                        ? slot.dayOfWeek.substring(0, 3)
                        : slot.dayOfWeek,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                title: Text(
                  '${_formatApiTime(slot.startTime)} – '
                  '${_formatApiTime(slot.endTime)}',
                  style: const TextStyle(fontSize: 12),
                ),
                subtitle: Text(slot.hallName),
                trailing: TextButton(
                  onPressed: () => _changeScheduleHall(
                    scheduleId: slot.id,
                    currentHallId: slot.hallId,
                  ),
                  child: const Text('Change hall'),
                ),
              ),

          _sectionTitle('Teachers', action: '+ Assign', onTap: _assignTeacher),

          if (apiClass == null)
            const Text(
              'Loading teacher information...',
              style: TextStyle(fontSize: 12, color: AppColors.authIcon),
            )
          else if (apiClass.teachers.isEmpty)
            const Text(
              'No teachers assigned to this class.',
              style: TextStyle(fontSize: 12, color: AppColors.authIcon),
            )
          else
            for (final teacher in apiClass.teachers)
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
              ),

          _sectionTitle('Next 4 weeks (${_sessions.length} sessions)'),

          if (_isSessionsLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(15),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_sessionsError != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unable to load sessions: $_sessionsError',
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
                TextButton(
                  onPressed: _loadSessions,
                  child: const Text('Try again'),
                ),
              ],
            )
          else if (_sessions.isEmpty)
            const Text(
              'No upcoming sessions.',
              style: TextStyle(color: AppColors.authIcon, fontSize: 12),
            )
          else
            for (final session in _sessions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  '${_formatApiDate(session['sessionDate']?.toString() ?? '')} · '
                  '${_formatApiTime(session['startTime']?.toString() ?? '')} – '
                  '${_formatApiTime(session['endTime']?.toString() ?? '')}',
                  style: const TextStyle(fontSize: 11),
                ),

                subtitle: Text(
                  '${session['hallName'] ?? 'No hall assigned'}'
                  ' · ${session['status'] ?? 'Unknown status'}',
                  style: const TextStyle(fontSize: 10),
                ),

                trailing:
                    [
                      'completed',
                      'cancelled',
                    ].contains(session['status']?.toString().toLowerCase())
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Move session',
                            icon: const Icon(
                              Icons.swap_horiz,
                              color: AppColors.primary,
                            ),
                            onPressed: () => _moveSession(session),
                          ),
                          IconButton(
                            tooltip: 'Cancel session',
                            icon: const Icon(
                              Icons.cancel_outlined,
                              color: Colors.red,
                            ),
                            onPressed: () => _cancelSession(session),
                          ),
                        ],
                      ),
              ),
        ],
      ),
    );
  }
}
