import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/student_service.dart';
import '../../core/services/class_api_service.dart';
import '../../core/services/payment_plan_service.dart';
import '../../models/student_model.dart';
import '../../models/class_model.dart';
import '../../models/academic_payment_plan_model.dart';
import '../../providers/enrollment_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/qr_scan_button.dart';
import '../../widgets/common/payment_plan_dropdown.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class EnrollStudentScreen extends StatefulWidget {
  final int instituteId;
  final int? studentId;
  final int? classId;
  final String? apiClassId;

  const EnrollStudentScreen({
    super.key,
    required this.instituteId,
    this.studentId,
    this.classId,
    this.apiClassId,
  });

  @override
  State<EnrollStudentScreen> createState() => _EnrollStudentScreenState();
}

class _EnrollStudentScreenState extends State<EnrollStudentScreen> {
  StudentModel? _student;
  InstituteClass? _selectedClass;
  AcademicPaymentPlanModel? _selectedPaymentPlan;

  List<AcademicPaymentPlanModel> _availablePaymentPlans = [];
  List<StudentModel> _students = [];
  List<InstituteClass> _classes = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    try {
      final students = await StudentService().getStudents(widget.instituteId);
      final classes = await ClassApiService().getClasses();
      final paymentPlans = await PaymentPlanService().getAcademicPaymentPlans();

      if (!mounted) return;

      setState(() {
        _students = students;
        _classes = classes;
        _availablePaymentPlans = paymentPlans;

        if (widget.studentId != null) {
          for (final student in students) {
            if (student.id == widget.studentId) {
              _student = student;
              break;
            }
          }
        }

        if (widget.apiClassId != null) {
          for (final item in classes) {
            if (item.apiId == widget.apiClassId) {
              _selectedClass = item;
              break;
            }
          }
        } else if (widget.classId != null) {
          for (final item in classes) {
            if (item.id == widget.classId) {
              _selectedClass = item;
              break;
            }
          }
        }

        _loading = false;
      });
    } catch (error) {
      debugPrint('Load enrollment options error: $error');

      if (!mounted) return;

      setState(() => _loading = false);

      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Unable to load enrollment options')),
      // );
      await AppMessageDialog.show(
        context,
        title: 'Loading Failed',
        message: 'Unable to load enrollment options.',
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _chooseStudent() async {
    final searchController = TextEditingController();
    String query = '';

    final chosen = await showModalBottomSheet<StudentModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, updateSheet) {
          final filtered = _students.where((student) {
            final q = query.toLowerCase();

            return student.name.toLowerCase().contains(q) ||
                student.studentCode.toLowerCase().contains(q) ||
                (student.mobile?.contains(q) ?? false) ||
                (student.nic?.toLowerCase().contains(q) ?? false) ||
                (student.qrCode?.toLowerCase().contains(q) ?? false);
          }).toList();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.75,
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(14),
                      child: Text(
                        'Choose student',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          updateSheet(() => query = value);
                        },
                        style: const TextStyle(
                          color: AppColors.authHeading,
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search name, phone, QR or student no.',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: QrScanButton(
                            scannerTitle: 'Scan student QR',
                            onScanned: (code) {
                              searchController.text = code;
                              updateSheet(() => query = code);
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final student = filtered[index];

                          return ListTile(
                            title: Text(student.name),
                            subtitle: Text(
                              '${student.studentCode} · ${student.grade}',
                            ),
                            onTap: () {
                              Navigator.pop(sheetContext, student);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    searchController.dispose();

    if (chosen != null && mounted) {
      setState(() => _student = chosen);
    }
  }

  Future<void> _chooseClass() async {
    final chosen = await showModalBottomSheet<InstituteClass>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: ListView(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Choose class',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              if (_classes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No classes available.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                for (final item in _classes)
                  ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                      '${item.code} · ${item.grade} · '
                      '${item.enrolledCount}/${item.maxStudents} students',
                    ),
                    onTap: () => Navigator.pop(sheetContext, item),
                  ),
            ],
          ),
        ),
      ),
    );

    if (chosen != null && mounted) {
      setState(() {
        _selectedClass = chosen;
        _selectedPaymentPlan = null;
      });
    }
  }

  Widget _selectionTile({
    required String title,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 3),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.moduleIconBackground,
          child: Icon(icon, color: AppColors.authHeading, size: 19),
        ),
        title: Text(
          value,
          style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
        ),
        subtitle: Text(title, style: const TextStyle(fontSize: 11)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.primary),
      ),
    );
  }

  List<String> _readMessages(dynamic value) {
    if (value == null) return [];

    if (value is List) {
      return value.map((item) {
        if (item is Map) {
          return (item['message'] ??
                  item['description'] ??
                  item['reason'] ??
                  item.toString())
              .toString();
        }
        return item.toString();
      }).toList();
    }

    if (value is String && value.isNotEmpty) {
      return [value];
    }

    return [];
  }

  Future<bool> _confirmWarnings(List<String> warnings) async {
    if (warnings.isEmpty) return true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Enrollment warnings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: warnings.map((warning) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('• $warning'),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    return confirmed == true;
  }

  Future<void> _enroll() async {
    final student = _student;
    final selectedClass = _selectedClass;
    final paymentPlan = _selectedPaymentPlan;

    if (student == null || selectedClass == null || paymentPlan == null) {
      return;
    }

    final studentGuid = student.studentId?.trim();
    final classGuid = selectedClass.apiId?.trim();

    if (studentGuid == null || studentGuid.isEmpty) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(
      //     content: Text('This student does not have a valid API student ID.'),
      //   ),
      // );
      await AppMessageDialog.show(
        context,
        title: 'Invalid Student',
        message: 'This student does not have a valid API student ID.',
        type: AppMessageType.error,
      );
      return;
    }

    if (classGuid == null || classGuid.isEmpty) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(
      //     content: Text('This class does not have a valid API class ID.'),
      //   ),
      // );
      await AppMessageDialog.show(
        context,
        title: 'Invalid Class',
        message: 'This class does not have a valid API class ID.',
        type: AppMessageType.error,
      );
      return;
    }

    final provider = context.read<EnrollmentProvider>();

    try {
      final check = await provider.checkEnrollment(
        studentId: studentGuid,
        classId: classGuid,
      );

      if (!mounted) return;

      final canEnroll = check['canEnroll'] == true;
      final problems = _readMessages(check['problems']);
      final warnings = _readMessages(check['warnings']);

      if (!canEnroll) {
        final messages = problems.isNotEmpty
            ? problems
            : ['The student cannot be enrolled in this class.'];

        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Cannot enroll student'),
            content: Text(messages.join('\n\n')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }

      final accepted = await _confirmWarnings(warnings);

      if (!accepted || !mounted) return;

      await provider.enroll(
        studentId: studentGuid,
        classId: classGuid,
        paymentPlanId: paymentPlan.id,
        acceptWarnings: true,
      );

      if (!mounted) return;

      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('Student enrolled successfully')),
      // );
      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Student enrolled successfully.',
        type: AppMessageType.success,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Enrollment Failed',
        message: 'Unable to enroll: $error',
        type: AppMessageType.error,
      );
      // ScaffoldMessenger.of(context)
      //     .showSnackBar(SnackBar(content: Text('Unable to enroll: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final seatsLeft = _selectedClass == null
        ? 0
        : _selectedClass!.maxStudents - _selectedClass!.enrolledCount;

    final gradeMismatch =
        _student != null &&
        _selectedClass != null &&
        _student!.grade.trim().toLowerCase() !=
            _selectedClass!.grade.trim().toLowerCase();

    final hasStudentGuid =
        _student?.studentId != null && _student!.studentId!.trim().isNotEmpty;

    final hasClassGuid =
        _selectedClass?.apiId != null &&
        _selectedClass!.apiId!.trim().isNotEmpty;

    final canEnroll =
        _student != null &&
        _selectedClass != null &&
        _selectedPaymentPlan != null &&
        hasStudentGuid &&
        hasClassGuid;

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        title: const Text('Enroll student'),
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Consumer<EnrollmentProvider>(
              builder: (context, provider, _) {
                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _selectionTile(
                      title: 'Student',
                      value: _student?.name ?? 'Choose student',
                      icon: Icons.person_outline,
                      onTap: _chooseStudent,
                    ),
                    _selectionTile(
                      title: 'Class',
                      value: _selectedClass?.name ?? 'Choose class',
                      icon: Icons.groups_outlined,
                      // onTap: widget.classId != null ? () {} : _chooseClass,
                      onTap:
                          (widget.classId != null || widget.apiClassId != null)
                          ? () {}
                          : _chooseClass,
                    ),
                    if (_student != null && _selectedClass != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.moduleIconBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              seatsLeft > 0
                                  ? 'Class capacity: $seatsLeft seats left'
                                  : 'Class capacity may be full',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.authHeading,
                              ),
                            ),
                            if (!hasStudentGuid)
                              const Text(
                                'This student is missing an API student ID.',
                                style: TextStyle(fontSize: 11),
                              ),
                            if (!hasClassGuid)
                              const Text(
                                'This class is missing an API class ID.',
                                style: TextStyle(fontSize: 11),
                              ),
                            if (gradeMismatch)
                              Text(
                                'Grade warning: The class is for '
                                '${_selectedClass!.grade}; the student '
                                'is in ${_student!.grade}.',
                                style: const TextStyle(fontSize: 11),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      PaymentPlanDropdown(
                        plans: _availablePaymentPlans,
                        selectedPlan: _selectedPaymentPlan,
                        onChanged: (plan) {
                          setState(() {
                            _selectedPaymentPlan = plan;
                          });
                        },
                      ),
                      const SizedBox(height: 5),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Choose an available payment plan for this enrollment.',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.authIcon,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        text: 'Enroll Student',
                        icon: Icons.how_to_reg,
                        isLoading: provider.isSaving,
                        onPressed: canEnroll && !provider.isSaving
                            ? _enroll
                            : null,
                      ),
                    ],
                  ],
                );
              },
            ),
    );
  }
}
