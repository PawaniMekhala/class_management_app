import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import 'session_roster_screen.dart';
import '../../providers/attendance_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/qr_scan_button.dart';
import '../../widgets/dialogs/app_message_dialog.dart';
import '../../models/attendance_api_model.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int _selectedTab = 0;
  bool _isEntry = true;
  AttendanceScanModel? _selectedStudent;
  EligibleAttendanceSession? _selectedSession;
  String? _studentSearchError;
  bool _isScanning = false;
  bool _isSubmitting = false;
  DateTime _selectedDate = DateTime.now();

  final TextEditingController _qrController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _qrController.dispose();
    super.dispose();
  }

  void _clearSelectedStudent() {
    setState(() {
      _selectedStudent = null;
      _selectedSession = null;
      _studentSearchError = null;
      _qrController.clear();
    });
  }

  Future<void> _searchStudent(String value) async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Attendance',
    )) {
      return;
    }
    final searchValue = value.trim();

    if (searchValue.isEmpty) {
      setState(() {
        _selectedStudent = null;
        _selectedSession = null;
        _studentSearchError = 'Please enter a student code or scan a QR code.';
      });
      return;
    }

    setState(() {
      _isScanning = true;
      _selectedStudent = null;
      _selectedSession = null;
      _studentSearchError = null;
    });

    try {
      final result = await context.read<AttendanceProvider>().scanStudent(
        searchValue,
      );

      if (!mounted) return;

      if (!result.valid) {
        throw Exception('Invalid student details.');
      }

      setState(() {
        _selectedStudent = result;
        _isScanning = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _selectedStudent = null;
        _studentSearchError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _confirmStudentEntry() async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Attendance',
    )) {
      return;
    }
    final student = _selectedStudent;
    final session = _selectedSession;

    if (student == null || session == null) {
      await AppMessageDialog.show(
        context,
        title: 'Missing Information',
        message: 'Please select an eligible class first.',
        type: AppMessageType.error,
      );
      return;
    }

    if (session.alreadyInside) {
      await AppMessageDialog.show(
        context,
        title: 'Already Inside',
        message: 'This student is already inside the selected class.',
        type: AppMessageType.info,
      );
      return;
    }

    final shouldConfirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Student Entry'),
        content: Text(
          'Student: ${student.fullName}\n'
          'Class: ${session.className}\n\n'
          'Mark this student as entered?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm Entry'),
          ),
        ],
      ),
    );

    if (shouldConfirm != true || !mounted) return;

    bool allowOverLimit = false;

    if (session.graceExceeded) {
      final approval = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Entry Limit Exceeded'),
          content: Text(
            session.paymentNote.isNotEmpty ? session.paymentNote : 'The student has exceeded the allowed unpaid entry limit. Do you want to allow entry?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Allow Entry'),
            ),
          ],
        ),
      );

      if (approval != true || !mounted) return;

      allowOverLimit = true;
    }

    setState(() => _isSubmitting = true);

    try {
      final result = await context.read<AttendanceProvider>().apiCheckIn(
        qrCode: _qrController.text.trim(),
        studentId: student.studentId,
        classSessionId: session.classSessionId,
        allowOverLimit: allowOverLimit,
      );

      if (!mounted) return;

      setState(() {
        _selectedStudent = null;
        _selectedSession = null;
        _qrController.clear();
        _isSubmitting = false;
      });

      await AppMessageDialog.show(
        context,
        title: 'Entry Recorded',
        message:
            '${result.studentName} successfully entered ${result.className}.',
        type: AppMessageType.success,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);

      await AppMessageDialog.show(
        context,
        title: 'Attendance Failed',
        message: 'Unable to record attendance:\n$e',
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _confirmStudentExit() async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Attendance',
    )) {
      return;
    }
    final student = _selectedStudent;
    final session = _selectedSession;

    if (student == null || session == null) return;

    if (!session.alreadyInside) {
      await AppMessageDialog.show(
        context,
        title: 'Not Checked In',
        message: 'This student is not currently inside this class.',
        type: AppMessageType.info,
      );
      return;
    }

    final shouldConfirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirm Student Exit'),
        content: Text(
          'Student: ${student.fullName}\n'
          'Class: ${session.className}\n\n'
          'Record this student as checked out?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm Exit'),
          ),
        ],
      ),
    );

    if (shouldConfirm != true || !mounted) return;

    setState(() => _isSubmitting = true);

    try {
      await context.read<AttendanceProvider>().apiCheckOut(
        qrCode: _qrController.text.trim(),
        studentId: student.studentId,
        reason: 'Other',
        remarks: 'Student checked out through attendance screen',
      );

      if (!mounted) return;

      setState(() {
        _selectedStudent = null;
        _selectedSession = null;
        _qrController.clear();
        _isSubmitting = false;
      });

      await AppMessageDialog.show(
        context,
        title: 'Exit Recorded',
        message: '${student.fullName} successfully checked out.',
        type: AppMessageType.success,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _isSubmitting = false);

      await AppMessageDialog.show(
        context,
        title: 'Exit Failed',
        message: 'Unable to record checkout:\n$e',
        type: AppMessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();
    final canViewAttendance = permissions.canViewModule('Attendance');
    final canCreateAttendance = permissions.canCreateModule('Attendance');
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: const Text(
          'Attendance',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: !canViewAttendance && !canCreateAttendance
          ? const Center(
              child: Text('You do not have permission to access attendance.'),
            )
          : Column(
              children: [
                // Gate and Classes tabs
                Row(
                  children: [
                    if (canCreateAttendance)
                      Expanded(child: _buildTab(title: 'Gate', index: 0)),
                    if (canViewAttendance)
                      Expanded(child: _buildTab(title: 'Classes', index: 1)),
                  ],
                ),

                const Divider(height: 1, color: AppColors.profileDivider),

                Expanded(
                  child: _selectedTab == 0
                      ? (canCreateAttendance
                            ? _buildGateTab()
                            : _buildClassesTab())
                      : (canViewAttendance
                            ? _buildClassesTab()
                            : _buildGateTab()),
                ),
              ],
            ),
    );
  }

  List<EligibleAttendanceSession> _getEligibleSessions() {
    return _selectedStudent?.eligibleClasses ?? <EligibleAttendanceSession>[];
  }

  String _formatSelectedDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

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

    final today = DateTime.now();

    final isToday =
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;

    final formattedDate =
        '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';

    return isToday ? '$formattedDate · Today' : formattedDate;
  }

  Widget _buildTab({required String title, required int index}) {
    final isSelected = _selectedTab == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? AppColors.primary : AppColors.authIcon,
              ),
            ),
          ),
          Container(
            height: 2,
            width: 28,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Entry / Exit toggle
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.profileDivider),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildGateModeButton(
                          title: 'Entry',
                          icon: Icons.check,
                          isSelected: _isEntry,
                          onTap: () {
                            if (_isEntry) return;

                            setState(() {
                              _isEntry = true;
                            });

                            _clearSelectedStudent();
                          },
                        ),
                      ),
                      Expanded(
                        child: _buildGateModeButton(
                          title: 'Exit',
                          icon: Icons.logout,
                          isSelected: !_isEntry,
                          onTap: () {
                            if (!_isEntry) return;

                            setState(() {
                              _isEntry = false;
                            });

                            _clearSelectedStudent();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.profileDivider),
                ),
                child: const Icon(
                  Icons.groups_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            _isEntry
                ? 'Scan student QR to check in'
                : 'Scan student QR to check out',
            style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
          ),

          const SizedBox(height: 5),

          // QR input field
          TextField(
            controller: _qrController,
            textInputAction: TextInputAction.done,
            onSubmitted: _searchStudent,
            decoration: InputDecoration(
              hintText: 'Enter student code or scan QR',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: AppColors.authHint,
              ),
              prefixIcon: const Icon(
                Icons.qr_code,
                color: AppColors.authIcon,
                size: 20,
              ),
              suffixIcon: QrScanButton(
                scannerTitle: _isEntry
                    ? 'Scan Student Entry QR'
                    : 'Scan Student Exit QR',
                onScanned: (value) {
                  _qrController.text = value;
                  _searchStudent(value);
                },
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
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

          if (_isScanning)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),

          if (_studentSearchError != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                _studentSearchError!,
                style: const TextStyle(color: Colors.red),
              ),
            ),

          if (_selectedStudent != null) ...[
            const SizedBox(height: 16),

            // Student information card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.profileDivider),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(radius: 24, child: Icon(Icons.person)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedStudent!.fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Student No: ${_selectedStudent!.studentNo}'),
                        Text('Student Code: ${_selectedStudent!.studentCode}'),
                        Text('Student Status: ${_selectedStudent!.status}'),

                        Text(
                          'Attendance Status: ${_selectedStudent!.eligibleClasses.any((session) => session.alreadyInside) ? 'Currently Inside' : 'Not Currently Inside'}',
                          style: TextStyle(
                            color:
                                _selectedStudent!.eligibleClasses.any(
                                  (session) => session.alreadyInside,
                                )
                                ? Colors.green
                                : AppColors.authIcon,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Payment Information',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text('Due: ${_selectedStudent!.totalDue}'),
                        Text('Overdue: ${_selectedStudent!.totalOverdue}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Enrolled and available classes
            const Text(
              'Eligible Classes',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 10),

            Builder(
              builder: (context) {
                final eligibleSessions = _getEligibleSessions();

                if (eligibleSessions.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'No eligible classes available at this time.',
                      style: TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  );
                }

                return Column(
                  children: eligibleSessions.map((session) {
                    final isSelected =
                        _selectedSession?.classSessionId ==
                        session.classSessionId;

                    final alreadyInside = session.alreadyInside;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      color: isSelected
                          ? const Color(0xFFE8ECFF)
                          : AppColors.surface,
                      child: ListTile(
                        onTap: () {
                          setState(() {
                            _selectedSession = session;
                          });
                        },
                        leading: Icon(
                          alreadyInside
                              ? Icons.check_circle
                              : isSelected
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: alreadyInside
                              ? Colors.green
                              : isSelected
                              ? AppColors.primary
                              : AppColors.authIcon,
                        ),
                        title: Text(
                          session.className,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${session.teacherName}\n'
                              '${session.hallName}\n'
                              '${session.paymentNote}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.authIcon,
                              ),
                            ),
                            const SizedBox(height: 5),
                            if (alreadyInside)
                              const Text(
                                'Already Entered · Attendance recorded',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: alreadyInside
                            ? const Icon(Icons.verified, color: Colors.green)
                            : isSelected
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                              )
                            : const Icon(
                                Icons.chevron_right,
                                color: AppColors.authIcon,
                              ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            // ENTRY / EXIT BUTTON
            if (_selectedSession != null &&
                ((_isEntry && !_selectedSession!.alreadyInside) ||
                    (!_isEntry && _selectedSession!.alreadyInside))) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting
                      ? null
                      : (_isEntry ? _confirmStudentEntry : _confirmStudentExit),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(_isEntry ? Icons.login : Icons.logout),
                  label: Text(
                    _isSubmitting
                        ? 'Processing...'
                        : (_isEntry ? 'Confirm Entry' : 'Confirm Exit'),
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
            ],

            // CANCEL/ NEXT STUDENT BUTTON HERE
            const SizedBox(height: 16),

            Center(
              child: TextButton(
                onPressed: _clearSelectedStudent,
                child: const Text(
                  'Cancel / Next Student',
                  style: TextStyle(color: AppColors.primary, fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGateModeButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : AppColors.authHeading,
              ),
              const SizedBox(width: 5),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.authHeading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassesTab() {
    if (!context.read<SelectedInstituteProvider>().canViewModule(
      'Attendance',
    )) {
      return const Center(
        child: Text('You do not have permission to view attendance.'),
      );
    }
    return FutureBuilder<List<AttendanceSessionModel>>(
      future: context.read<AttendanceProvider>().loadAttendanceSessions(
        date: _selectedDate,
      ),
      builder: (context, snapshot) {
        return Column(
          children: [
            // Date navigation
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedDate = _selectedDate.subtract(
                          const Duration(days: 1),
                        );
                      });
                    },
                  ),
                  Expanded(
                    child: Text(
                      _formatSelectedDate(_selectedDate),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right,
                      color: AppColors.primary,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedDate = _selectedDate.add(
                          const Duration(days: 1),
                        );
                      });
                    },
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.profileDivider),

            Expanded(
              child: snapshot.connectionState == ConnectionState.waiting
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : snapshot.hasError
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Unable to load classes.\n${snapshot.error}',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              setState(() {});
                            },
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    )
                  : (snapshot.data ?? []).isEmpty
                  ? const Center(
                      child: Text(
                        'No classes scheduled for this date.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.authIcon,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: snapshot.data!.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final session = snapshot.data![index];

                        return Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.profileDivider,
                              ),
                            ),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFE3E7FF),
                                child: Icon(
                                  Icons.access_time,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                session.className,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 5),
                                child: Text(
                                  '${session.classCode}\n'
                                  '${session.teacherName} · '
                                  '${session.hallName}\n'
                                  '${session.status} · '
                                  '${session.inside} inside / '
                                  '${session.enrolled} enrolled',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.authIcon,
                                  ),
                                ),
                              ),
                              isThreeLine: true,
                              trailing: const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: AppColors.authIcon,
                              ),
                              onTap: () {
                                final attendanceProvider = context
                                    .read<AttendanceProvider>();
                                final selectedInstituteProvider = context
                                    .read<SelectedInstituteProvider>();

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MultiProvider(
                                      providers: [
                                        ChangeNotifierProvider<
                                          AttendanceProvider
                                        >.value(value: attendanceProvider),
                                        ChangeNotifierProvider<
                                          SelectedInstituteProvider
                                        >.value(
                                          value: selectedInstituteProvider,
                                        ),
                                      ],
                                      child: SessionRosterScreen(
                                        session: session,
                                      ),
                                    ),
                                  ),
                                );
                              },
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
}
