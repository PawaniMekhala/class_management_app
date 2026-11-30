// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../../models/attendance_model.dart';
// import '../../providers/attendance_provider.dart';

// import '../../core/theme/app_colors.dart';
// import '../../models/class_model.dart';
// import '../../widgets/dialogs/app_message_dialog.dart';

// class SessionRosterScreen extends StatelessWidget {
//   final InstituteClass classItem;
//   final ClassSlot slot;
//   final DateTime sessionDate;

//   const SessionRosterScreen({
//     super.key,
//     required this.classItem,
//     required this.slot,
//     required this.sessionDate,
//   });

//   String _formatTime(String time) {
//     final parts = time.split(':');
//     if (parts.length != 2) return time;

//     final hour = int.tryParse(parts[0]);
//     final minute = int.tryParse(parts[1]);

//     if (hour == null || minute == null) return time;

//     final period = hour >= 12 ? 'PM' : 'AM';
//     final displayHour = hour % 12 == 0 ? 12 : hour % 12;

//     return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
//   }

//   String _formatDate(DateTime date) {
//     const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

//     const months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec',
//     ];

//     return '${weekdays[date.weekday - 1]} '
//         '${date.day} ${months[date.month - 1]}';
//   }

//   String _getStatusText(AttendanceStatus status) {
//     switch (status) {
//       case AttendanceStatus.notEntered:
//         return 'Not entered';

//       case AttendanceStatus.inside:
//         return 'Inside';

//       case AttendanceStatus.left:
//         return 'Left';

//       case AttendanceStatus.done:
//         return 'Done';

//       case AttendanceStatus.absent:
//         return 'Absent';
//     }
//   }

//   Future<void> _confirmEndClass(BuildContext context) async {
//     final shouldEnd = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('End Class?'),
//         content: const Text(
//           'Are you sure you want to end this class session? '
//           'Students currently inside will be marked as inactive, '
//           'and students who never entered will be marked absent.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(dialogContext, true),
//             child: const Text('End Class'),
//           ),
//         ],
//       ),
//     );

//     if (shouldEnd != true || !context.mounted) return;

//     try {
//       await context.read<AttendanceProvider>().endSession(
//         instituteId: classItem.instituteId,
//         classId: classItem.id,
//         date: sessionDate,
//         startTime: slot.startTime,
//         enrolledStudentIds: classItem.students.map((s) => s.id).toList(),
//       );

//       if (!context.mounted) return;

//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   const SnackBar(content: Text('Class session ended successfully.')),
//       // );
//       await AppMessageDialog.show(
//         context,
//         title: 'Class Completed',
//         message: 'The class session has been ended successfully.',
//         type: AppMessageType.success,
//       );
//     } catch (e) {
//       if (!context.mounted) return;

//       // ScaffoldMessenger.of(context)
//       //     .showSnackBar(SnackBar(content: Text('Unable to end class: $e')));
//       await AppMessageDialog.show(
//         context,
//         title: 'End Class Failed',
//         message: 'Unable to end the class session.\n\n$e',
//         type: AppMessageType.error,
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final teacherName = classItem.teachers.isNotEmpty
//         ? classItem.teachers.first.name
//         : 'No teacher assigned';

//     final attendanceProvider = context.watch<AttendanceProvider>();

//     final records = attendanceProvider.getSessionRecords(
//       instituteId: classItem.instituteId,
//       classId: classItem.id,
//       date: sessionDate,
//       startTime: slot.startTime,
//     );

//     final isEnded = attendanceProvider.isSessionEnded(
//       instituteId: classItem.instituteId,
//       classId: classItem.id,
//       date: sessionDate,
//       startTime: slot.startTime,
//     );

//     final insideCount = records
//         .where((r) => r.status == AttendanceStatus.inside)
//         .length;

//     final leftCount = records
//         .where((r) => r.status == AttendanceStatus.left)
//         .length;

//     final doneCount = records
//         .where((r) => r.status == AttendanceStatus.done)
//         .length;

//     final absentCount = records
//         .where((r) => r.status == AttendanceStatus.absent)
//         .length;

//     return Scaffold(
//       backgroundColor: AppColors.profileBackground,
//       appBar: AppBar(
//         backgroundColor: AppColors.profileBackground,
//         foregroundColor: AppColors.authHeading,
//         elevation: 0,
//         title: Text(
//           classItem.name,
//           style: const TextStyle(
//             fontSize: 17,
//             fontWeight: FontWeight.w600,
//             color: AppColors.authHeading,
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Class summary card
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: AppColors.surface,
//                 borderRadius: BorderRadius.circular(14),
//                 border: Border.all(color: AppColors.profileDivider),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           '${classItem.code} · ${_formatDate(sessionDate)}',
//                           style: const TextStyle(
//                             fontSize: 12,
//                             color: AppColors.authIcon,
//                           ),
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 5,
//                         ),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFF0F2FF),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           isEnded ? 'Completed' : 'Scheduled',
//                           style: TextStyle(
//                             fontSize: 11,
//                             color: AppColors.primary,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     '${_formatTime(slot.startTime)} – '
//                     '${_formatTime(slot.endTime)} · '
//                     '${slot.hallName} · $teacherName',
//                     style: const TextStyle(
//                       fontSize: 12,
//                       color: AppColors.authHeading,
//                     ),
//                   ),
//                   const SizedBox(height: 18),

//                   // Attendance statistics
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       _buildStat('${classItem.enrolledCount}', 'Enrolled'),
//                       _buildStat('$insideCount', 'Inside'),
//                       _buildStat('$leftCount', 'Left'),
//                       _buildStat('$doneCount', 'Done'),
//                       _buildStat('$absentCount', 'Absent'),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   const Text(
//                     'Late 0 · Unpaid entries 0',
//                     style: TextStyle(fontSize: 11, color: AppColors.authIcon),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 12),

//             // End Class button
//             SizedBox(
//               width: double.infinity,
//               height: 42,
//               child: ElevatedButton.icon(
//                 onPressed: isEnded ? null : () => _confirmEndClass(context),
//                 icon: const Icon(Icons.stop_circle_outlined),
//                 label: Text(isEnded ? 'Class Completed' : 'End Class'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.primary,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//               ),
//             ),

//             const SizedBox(height: 22),

//             const Text(
//               'Students',
//               style: TextStyle(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.authHeading,
//               ),
//             ),

//             const SizedBox(height: 10),

//             // Reuse enrolled students from the class model
//             if (classItem.students.isEmpty)
//               const Padding(
//                 padding: EdgeInsets.symmetric(vertical: 20),
//                 child: Text(
//                   'No students enrolled in this class.',
//                   style: TextStyle(color: AppColors.authIcon, fontSize: 13),
//                 ),
//               )
//             else
//               ...classItem.students.map((student) {
//                 AttendanceStatus status = AttendanceStatus.notEntered;

//                 for (final record in records) {
//                   if (record.studentId == student.id) {
//                     status = record.status;
//                     break;
//                   }
//                 }

//                 return ListTile(
//                   contentPadding: EdgeInsets.zero,
//                   leading: Icon(
//                     status == AttendanceStatus.done
//                         ? Icons.check_circle_outline
//                         : status == AttendanceStatus.absent
//                         ? Icons.cancel_outlined
//                         : status == AttendanceStatus.inside
//                         ? Icons.login
//                         : Icons.access_time,
//                     color: status == AttendanceStatus.done
//                         ? Colors.green
//                         : status == AttendanceStatus.absent
//                         ? Colors.red
//                         : AppColors.authIcon,
//                   ),
//                   title: Text(
//                     student.name,
//                     style: const TextStyle(fontSize: 13),
//                   ),
//                   subtitle: Text(
//                     _getStatusText(status),
//                     style: const TextStyle(
//                       fontSize: 11,
//                       color: AppColors.authIcon,
//                     ),
//                   ),
//                 );
//               }),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStat(String value, String label) {
//     return Column(
//       children: [
//         Text(
//           value,
//           style: const TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: AppColors.authHeading,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: const TextStyle(fontSize: 10, color: AppColors.authIcon),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/attendance_api_model.dart';
import '../../providers/attendance_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class SessionRosterScreen extends StatefulWidget {
  final AttendanceSessionModel session;

  const SessionRosterScreen({super.key, required this.session});

  @override
  State<SessionRosterScreen> createState() => _SessionRosterScreenState();
}

class _SessionRosterScreenState extends State<SessionRosterScreen> {
  late Future<List<AttendanceRosterStudentModel>> _rosterFuture;

  bool _isEnding = false;
  late bool _isEnded;

  @override
  void initState() {
    super.initState();

    _isEnded = widget.session.status.toLowerCase() == 'completed';
    _loadRoster();
  }

  void _loadRoster() {
    _rosterFuture = context.read<AttendanceProvider>().loadSessionRoster(
      classSessionId: widget.session.classSessionId,
    );
  }

  Future<void> _refreshRoster() async {
    setState(_loadRoster);
    await _rosterFuture;
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '--';

    final hour = dateTime.hour;
    final minute = dateTime.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;

    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '--';

    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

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

    return '${weekdays[date.weekday - 1]} '
        '${date.day} ${months[date.month - 1]}';
  }

  String _statusText(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'Inside';

      case 'checkedout':
        return 'Checked Out';

      case 'completed':
        return 'Completed';

      case 'absent':
        return 'Absent';

      case 'scheduled':
        return 'Not Entered';

      default:
        return status;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'completed':
        return Colors.green;

      case 'checkedout':
        return Colors.blue;

      case 'absent':
        return Colors.red;

      case 'scheduled':
        return Colors.orange;

      default:
        return AppColors.authIcon;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Icons.login;

      case 'checkedout':
        return Icons.logout;

      case 'completed':
        return Icons.check_circle_outline;

      case 'absent':
        return Icons.cancel_outlined;

      case 'scheduled':
        return Icons.access_time;

      default:
        return Icons.help_outline;
    }
  }

  Future<void> _confirmEndClass() async {
    final shouldEnd = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End Class?'),
        content: const Text(
          'Are you sure you want to end this class session?\n\n'
          'Students currently inside will be checked out, '
          'and students who never attended will be marked absent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('End Class'),
          ),
        ],
      ),
    );

    if (shouldEnd != true || !mounted) return;

    setState(() => _isEnding = true);

    try {
      await context.read<AttendanceProvider>().endClassBySessionId(
        classSessionId: widget.session.classSessionId,
      );

      if (!mounted) return;

      setState(() {
        _isEnded = true;
        _isEnding = false;
        _loadRoster();
      });

      await AppMessageDialog.show(
        context,
        title: 'Class Completed',
        message: 'The class session has been ended successfully.',
        type: AppMessageType.success,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isEnding = false);

      await AppMessageDialog.show(
        context,
        title: 'End Class Failed',
        message: 'Unable to end the class session.\n\n$e',
        type: AppMessageType.error,
      );
    }
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.authHeading,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.authIcon),
        ),
      ],
    );
  }

  Widget _buildRoster(List<AttendanceRosterStudentModel> students) {
    final insideCount = students
        .where((s) => s.status.toLowerCase() == 'active')
        .length;

    final checkedOutCount = students
        .where((s) => s.status.toLowerCase() == 'checkedout')
        .length;

    final completedCount = students
        .where((s) => s.status.toLowerCase() == 'completed')
        .length;

    final absentCount = students
        .where((s) => s.status.toLowerCase() == 'absent')
        .length;

    final lateCount = students.where((s) => s.isLate).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Class summary card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.profileDivider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${widget.session.classCode} · '
                      '${_formatDate(widget.session.date)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.authIcon,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F2FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _isEnded ? 'Completed' : widget.session.status,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${_formatTime(widget.session.startTime)} – '
                '${_formatTime(widget.session.endTime)} · '
                '${widget.session.hallName} · '
                '${widget.session.teacherName}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.authHeading,
                ),
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStat('${widget.session.enrolled}', 'Enrolled'),
                  _buildStat('$insideCount', 'Inside'),
                  _buildStat('$checkedOutCount', 'Left'),
                  _buildStat('$completedCount', 'Done'),
                  _buildStat('$absentCount', 'Absent'),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                'Late $lateCount · '
                'Unpaid entries ${widget.session.unpaidEntries}',
                style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // End Class button
        SizedBox(
          width: double.infinity,
          height: 42,
          child: ElevatedButton.icon(
            onPressed: (_isEnded || _isEnding) ? null : _confirmEndClass,
            icon: _isEnding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.stop_circle_outlined),
            label: Text(
              _isEnding
                  ? 'Ending Class...'
                  : _isEnded
                  ? 'Class Completed'
                  : 'End Class',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'Students',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),

        const SizedBox(height: 10),

        if (students.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'No students found in this class session.',
              style: TextStyle(color: AppColors.authIcon, fontSize: 13),
            ),
          )
        else
          ...students.map((student) {
            final color = _statusColor(student.status);

            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_statusIcon(student.status), color: color),
              title: Text(
                student.fullName,
                style: const TextStyle(fontSize: 13),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${student.studentNo} · '
                    '${_statusText(student.status)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (student.checkInTime != null)
                    Text(
                      'In: ${_formatTime(student.checkInTime)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.authIcon,
                      ),
                    ),
                  if (student.checkOutTime != null)
                    Text(
                      'Out: ${_formatTime(student.checkOutTime)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.authIcon,
                      ),
                    ),
                ],
              ),
              isThreeLine: true,
              trailing: student.isLate
                  ? const Text(
                      'LATE',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: Text(
          widget.session.className,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh roster',
            onPressed: _refreshRoster,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<AttendanceRosterStudentModel>>(
        future: _rosterFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 36,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load the student roster.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _refreshRoster,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final students = snapshot.data ?? [];

          return RefreshIndicator(
            onRefresh: _refreshRoster,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: _buildRoster(students),
            ),
          );
        },
      ),
    );
  }
}
