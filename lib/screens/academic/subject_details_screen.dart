import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/academic_subject_service.dart';
import '../../models/academic_subject_model.dart';
import '../../providers/academic_subject_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../providers/master_subject_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class SubjectDetailsScreen extends StatefulWidget {
  final int instituteId;
  final String? subjectId;

  const SubjectDetailsScreen({
    super.key,
    required this.instituteId,
    this.subjectId,
  });

  @override
  State<SubjectDetailsScreen> createState() => _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<SubjectDetailsScreen> {
  bool _hasScreenPermission() {
    final permissions = context.read<SelectedInstituteProvider>();

    return _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canViewModule('Academic');
  }

  bool _canModify() {
    final permissions = context.read<SelectedInstituteProvider>();

    return _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canEditModule('Academic');
  }

  final _formKey = GlobalKey<FormState>();
  final _service = AcademicSubjectService();

  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _descriptionController = TextEditingController();

  AcademicSubjectModel? _original;

  String? _educationCategory;
  String? _masterSubjectName;
  String? _masterSubjectId;

  String _subjectType = 'Subject';

  bool _isLoading = false;
  bool _isSaving = false;

  bool get _isNew => widget.subjectId == null;

  @override
  void initState() {
    super.initState();

    _loadEducationCategories();

    if (!_isNew) {
      _loadSubject();
    }
  }

  Future<void> _loadEducationCategories() async {
    if (!_hasScreenPermission()) return;
    final provider = context.read<AcademicSubjectProvider>();

    if (provider.allSubjects.isEmpty && !provider.isLoading) {
      await provider.loadSubjects(widget.instituteId);
    }
  }

  Future<void> _loadSubject() async {
    if (!_hasScreenPermission()) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }
    setState(() => _isLoading = true);

    try {
      final subject = await _service.getSubjectById(widget.subjectId!);

      if (!mounted) return;

      setState(() {
        _original = subject;

        _educationCategory = subject.educationCategory;
        _masterSubjectName = subject.masterSubjectName;
        _masterSubjectId = subject.masterSubjectId;
        _subjectType = subject.subjectType;

        _nameController.text = subject.name;
        _codeController.text = subject.code;
        _descriptionController.text = subject.description;
      });
    } catch (e) {
      debugPrint('SUBJECT DETAILS ERROR: $e');

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Load Failed',
        message: 'Unable to load subject.',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _save() async {
    if (!_canModify()) return;
    if (_isSaving || !_formKey.currentState!.validate()) return;

    if (_educationCategory == null) {
      await AppMessageDialog.show(
        context,
        title: 'Missing Information',
        message: 'Please select an education category.',
        type: AppMessageType.error,
      );
      return;
    }

    final subject = AcademicSubjectModel(
      id: _original?.id ?? '',
      name: _nameController.text.trim(),
      code: _codeController.text.trim(),
      subjectType: _subjectType,
      educationCategory: _educationCategory ?? '',
      masterSubjectId: _masterSubjectId,
      masterSubjectName: _masterSubjectName,
      description: _descriptionController.text.trim(),
      classCount: _original?.classCount ?? 0,
      courseCount: _original?.courseCount ?? 0,
    );

    setState(() => _isSaving = true);

    try {
      await context.read<AcademicSubjectProvider>().saveSubject(subject);

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: _isNew ? 'Subject Created' : 'Subject Updated',
        message: _isNew
            ? 'The subject has been created successfully.'
            : 'The subject has been updated successfully.',
        type: AppMessageType.success,
        onPressed: () {
          Navigator.pop(context, true);
        },
      );
    } catch (e) {
      if (!mounted) return;
      debugPrint('SAVE SUBJECT ERROR: $e');

      await AppMessageDialog.show(
        context,
        title: 'Save Failed',
        message: 'Unable to save subject. Please try again.',
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    if (!context.read<SelectedInstituteProvider>().canDeleteModule(
      'Academic',
    )) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete subject?'),
        content: const Text(
          'This subject will be removed from the institute. '
          'Subjects used by classes cannot be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted || _original == null) return;

    try {
      await context.read<AcademicSubjectProvider>().deleteSubject(
        widget.instituteId,
        _original!.id,
      );

      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Subject Deleted',
        message: 'The subject has been deleted successfully.',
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
        title: 'Delete Failed',
        message: error.toString().replaceFirst('Exception: ', ''),
        type: AppMessageType.error,
      );
    }
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    bool requiredField = false,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        maxLines: maxLines,
        cursorColor: AppColors.primary,
        style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12, color: AppColors.authIcon),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 17,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.profileDivider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
        validator: (value) {
          if (requiredField && (value == null || value.trim().isEmpty)) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canAccessScreen = _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canViewModule('Academic');

    final canModify = _isNew
        ? permissions.canCreateModule('Academic')
        : permissions.canEditModule('Academic');

    final canDelete = permissions.canDeleteModule('Academic');
    const allEducationCategories = [
      'Nursery',
      'Primary',
      'Secondary',
      'AdvancedLevel',
      'Higher',
    ];

    final educationCategories = _subjectType == 'Module'
        ? ['Higher']
        : allEducationCategories;

    if (_educationCategory != null &&
        _educationCategory!.isNotEmpty &&
        !educationCategories.contains(_educationCategory)) {
      educationCategories.add(_educationCategory!);
    }

    final masterSubjects = context.watch<MasterSubjectProvider>().byCategory(
      _educationCategory ?? '',
    );

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: Text(
          _isNew ? 'New subject' : (_original?.name ?? 'Subject details'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!_isNew && _original != null && canDelete)
            IconButton(
              tooltip: 'Delete subject',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: !canAccessScreen
          ? const Center(
              child: Text('You do not have permission to access this subject.'),
            )
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !_isNew && _original == null
          ? const Center(child: Text('Subject not found'))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 35),
                children: [
                  DropdownButtonFormField<String>(
                    key: ValueKey('level-$_educationCategory'),
                    initialValue: _educationCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Education level',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: educationCategories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(
                          category == 'AdvancedLevel'
                              ? 'Advanced Level'
                              : category,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: canModify
                        ? (value) {
                            setState(() {
                              _educationCategory = value;
                              _masterSubjectId = null;
                              _masterSubjectName = null;
                            });
                          }
                        : null,
                    validator: (value) =>
                        value == null ? 'Select education level' : null,
                  ),

                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 6, 0, 15),
                    child: Text(
                      'Used by classes or courses — level and type '
                      'are fixed for existing subjects',
                      style: TextStyle(fontSize: 10, color: AppColors.authIcon),
                    ),
                  ),

                  if (_isNew) ...[
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'This is a module',
                        style: TextStyle(fontSize: 12),
                      ),
                      // value: _isModule,
                      value: _subjectType == 'Module',
                      activeThumbColor: AppColors.primary,

                      onChanged: canModify && _isNew
                          ? (value) {
                              setState(() {
                                _subjectType = value ? 'Module' : 'Subject';

                                if (value) {
                                  _educationCategory = 'Higher';
                                  _masterSubjectId = null;
                                  _masterSubjectName = null;
                                }
                              });
                            }
                          : null,
                    ),
                    const SizedBox(height: 10),
                  ],
                  DropdownButtonFormField<String>(
                    initialValue: _masterSubjectId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Master subject',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: masterSubjects.map((subject) {
                      return DropdownMenuItem<String>(
                        value: subject.id,
                        child: Text(
                          subject.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    }).toList(),
                    onChanged: canModify
                        ? (value) {
                            final selected = masterSubjects.firstWhere(
                              (e) => e.id == value,
                            );

                            setState(() {
                              _masterSubjectId = value;
                              _masterSubjectName = selected.name;
                            });
                          }
                        : null,
                  ),

                  const Padding(
                    padding: EdgeInsets.fromLTRB(12, 6, 0, 15),
                    child: Text(
                      'Links your subject to the national catalog '
                      '(for search and teacher matching)',
                      style: TextStyle(fontSize: 10, color: AppColors.authIcon),
                    ),
                  ),

                  _textField(
                    label: 'Subject name',
                    controller: _nameController,
                    requiredField: true,
                    readOnly: !canModify,
                  ),

                  _textField(
                    label: 'Code (optional)',
                    controller: _codeController,
                    readOnly: !canModify,
                  ),

                  _textField(
                    label: 'Description (optional)',
                    controller: _descriptionController,
                    maxLines: 3,
                    readOnly: !canModify,
                  ),

                  const SizedBox(height: 5),

                  if (canModify)
                    PrimaryButton(
                      text: 'Save',
                      isLoading: _isSaving,
                      onPressed: _save,
                    ),
                ],
              ),
            ),
    );
  }
}
