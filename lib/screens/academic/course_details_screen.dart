import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/academic_course_service.dart';
import '../../core/services/academic_subject_service.dart';
import '../../models/academic_course_api_model.dart';
import '../../models/academic_payment_plan_model.dart';
import '../../core/services/payment_plan_service.dart';
import '../../providers/academic_course_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class CourseDetailsScreen extends StatefulWidget {
  final int instituteId;
  final String? courseId;

  const CourseDetailsScreen({
    super.key,
    required this.instituteId,
    this.courseId,
  });

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = AcademicCourseService();
  final _subjectService = AcademicSubjectService();
  final _paymentPlanService = PaymentPlanService();

  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _categories = const [
    'Certificate',
    'Diploma',
    // 'Higher Diploma',
    'Degree',
    // 'Short Course',
    // 'Other',
  ];

  AcademicCourseApiModel? _original;
  List<AcademicPaymentPlanModel> _paymentPlans = [];
  Map<String, String> _moduleNames = {};

  String? _category;
  String? _paymentPlanId;
  final List<String> _moduleIds = [];

  bool _isLoading = true;
  bool _isSaving = false;

  bool get _isNew => widget.courseId == null;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final permissions = context.read<SelectedInstituteProvider>();

    final canAccess = _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canViewModule('Academic');

    if (!canAccess) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }
    try {
      final courses = await _service.getCourses();
      final plans = await _paymentPlanService.getAcademicPaymentPlans();
      final subjects = await _subjectService.getSubjects(widget.instituteId);

      AcademicCourseApiModel? course;

      if (!_isNew) {
        for (final item in courses) {
          if (item.id == widget.courseId) {
            course = item;
            break;
          }
        }

        if (course == null) throw Exception('Course not found');
      }

      if (!mounted) return;

      setState(() {
        _original = course;
        _paymentPlans = plans;

        _moduleNames = {
          for (final subject in subjects)
            if (subject.subjectType.toLowerCase() == 'module')
              subject.id: subject.name,
        };

        if (course != null) {
          _nameController.text = course.name;
          _durationController.text = course.durationMonths.toString();
          _codeController.text = course.code;
          _descriptionController.text = course.description;
          _category = course.courseType;
          _paymentPlanId = course.paymentPlanId;
          _moduleIds.addAll(course.modules.map((module) => module.subjectId));
        }

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      await AppMessageDialog.show(
        context,
        title: 'Unable to Load Course',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    }
  }

  Future<void> _addModule() async {
    final permissions = context.read<SelectedInstituteProvider>();

    final canModify = _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canEditModule('Academic');

    if (!canModify) return;
    final available = _moduleNames.entries
        .where((entry) => !_moduleIds.contains(entry.key))
        .toList();

    final selectedId = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: SizedBox(
          height: 350,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Add module',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: available.isEmpty
                    ? const Center(child: Text('No more modules available'))
                    : ListView.builder(
                        itemCount: available.length,
                        itemBuilder: (context, index) {
                          final module = available[index];

                          return ListTile(
                            title: Text(module.value),
                            onTap: () =>
                                Navigator.pop(sheetContext, module.key),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    if (!mounted || selectedId == null) return;

    setState(() => _moduleIds.add(selectedId));
  }

  Future<void> _saveCourse() async {
    final permissions = context.read<SelectedInstituteProvider>();

    final canSave = _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canEditModule('Academic');

    if (!canSave) return;
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final course = AcademicCourseApiModel(
      id: _original?.id ?? '',
      name: _nameController.text.trim(),
      courseType: _category!,
      durationMonths: int.parse(_durationController.text.trim()),
      code: _codeController.text.trim(),
      description: _descriptionController.text.trim(),
      paymentPlanId: _paymentPlanId,
      moduleIds: List.of(_moduleIds),
    );

    setState(() => _isSaving = true);

    try {
      await context.read<AcademicCourseProvider>().saveCourse(course);

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Course Saved',
        message: 'The course has been saved successfully.',
        type: AppMessageType.success,
        onPressed: () {
          Navigator.pop(context, true);
        },
      );
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Unable to Save Course',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteCourse() async {
    if (!context.read<SelectedInstituteProvider>().canDeleteModule(
      'Academic',
    )) {
      return;
    }
    if (_original == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete course?'),
        content: const Text('Are you sure you want to delete this course?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<AcademicCourseProvider>().deleteCourse(
        widget.instituteId,
        _original!.id,
      );

      if (!mounted) return;
      await AppMessageDialog.show(
        context,
        title: 'Course Deleted',
        message: 'The course has been deleted successfully.',
        type: AppMessageType.success,
        onPressed: () {
          Navigator.pop(context, true);
        },
      );
    } catch (error) {
      if (!mounted) return;
      debugPrint('DELETE SUBJECT ERROR: $error');

      await AppMessageDialog.show(
        context,
        title: 'Unable to delete course.',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    }
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType? keyboardType,
    bool requiredField = false,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      readOnly: readOnly,
      keyboardType: keyboardType,
      cursorColor: AppColors.primary,
      style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 12, color: AppColors.authIcon),
        filled: true,

        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 16,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.profileDivider),
        ),
      ),

      validator:
          validator ??
          (value) {
            if (requiredField && (value == null || value.trim().isEmpty)) {
              return 'Please enter $label';
            }
            return null;
          },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewAcademic = permissions.canViewModule('Academic');
    final canCreateAcademic = permissions.canCreateModule('Academic');
    final canEditAcademic = permissions.canEditModule('Academic');
    final canDeleteAcademic = permissions.canDeleteModule('Academic');

    final canAccessScreen = _isNew ? canCreateAcademic : canViewAcademic;

    final canModifyCourse = _isNew ? canCreateAcademic : canEditAcademic;
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        title: Text(
          _isNew ? 'New course' : (_original?.name ?? 'Course details'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!_isNew && _original != null && canDeleteAcademic)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteCourse,
            ),
        ],
      ),
      body: !canAccessScreen
          ? const Center(
              child: Text('You do not have permission to access this course.'),
            )
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !_isNew && _original == null
          ? const Center(child: Text('Course not found'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 35),
                children: [
                  _field(
                    label: 'Course name',
                    controller: _nameController,
                    requiredField: true,
                    readOnly: !canModifyCourse,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _category,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(),
                          ),
                          items: _categories.map((category) {
                            return DropdownMenuItem(
                              value: category,
                              child: Text(
                                category,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                          onChanged: canModifyCourse
                              ? (value) {
                                  setState(() => _category = value);
                                }
                              : null,
                          validator: (value) =>
                              value == null ? 'Select category' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _field(
                          label: 'Duration (months)',
                          controller: _durationController,
                          keyboardType: TextInputType.number,
                          readOnly: !canModifyCourse,
                          validator: (value) {
                            final months = int.tryParse(value?.trim() ?? '');
                            if (months == null || months <= 0) {
                              return 'Enter valid months';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  _field(
                    label: 'Code (optional)',
                    controller: _codeController,
                    readOnly: !canModifyCourse,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    label: 'Description (optional)',
                    controller: _descriptionController,
                    maxLines: 3,
                    readOnly: !canModifyCourse,
                  ),
                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    initialValue: _paymentPlanId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Payment plan',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('No payment plan'),
                      ),
                      ..._paymentPlans.map(
                        (plan) => DropdownMenuItem<String>(
                          value: plan.id,
                          child: Text(
                            plan.name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                    onChanged: canModifyCourse
                        ? (value) {
                            setState(() {
                              _paymentPlanId = value;
                            });
                          }
                        : null,
                  ),

                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 6, 0, 18),
                    child: Text(
                      'Default fee plan for the course classes',
                      style: TextStyle(fontSize: 10, color: AppColors.authIcon),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Modules (${_moduleIds.length})',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.authHeading,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: canModifyCourse ? _addModule : null,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add module'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  ReorderableListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: _moduleIds.length,
                    onReorderItem: (oldIndex, newIndex) {
                      setState(() {
                        // if (newIndex > oldIndex) newIndex--;
                        final item = _moduleIds.removeAt(oldIndex);
                        _moduleIds.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final moduleId = _moduleIds[index];

                      return Row(
                        key: ValueKey(moduleId),
                        children: [
                          ReorderableDragStartListener(
                            index: index,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.drag_handle,
                                size: 19,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${index + 1}. '
                              '${_moduleNames[moduleId] ?? "Module #$moduleId"}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.authHeading,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _moduleIds.removeAt(index);
                              });
                            },
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  if (canModifyCourse)
                    PrimaryButton(
                      text: 'Save course',
                      isLoading: _isSaving,
                      onPressed: _saveCourse,
                    ),
                ],
              ),
            ),
    );
  }
}
