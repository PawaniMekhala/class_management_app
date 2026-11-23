import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/hall_service.dart';
import '../../core/services/class_api_service.dart';
import '../../core/services/reference_data_service.dart';
import '../../models/class_model.dart';
import '../../models/hall_model.dart';
import '../../providers/class_provider.dart';
import '../../widgets/buttons/primary_button.dart';

class ClassFormScreen extends StatefulWidget {
  final int instituteId;

  const ClassFormScreen({super.key, required this.instituteId});

  @override
  State<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends State<ClassFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _capacity = TextEditingController(text: '50');
  final _description = TextEditingController();

  final ReferenceDataService _referenceService = ReferenceDataService();

  static const Map<String, String> _categories = {
    'Nursery': 'Nursery',
    'Primary': 'Primary',
    'Secondary (Grade 6–11)': 'Secondary',
    'Advanced Level (A/L)': 'AdvancedLevel',
    'Higher Education': 'Higher',
  };

  String _level = 'Advanced Level (A/L)';
  String? _selectedGradeId;
  String? _selectedSubjectId;
  String? _selectedTeacherId;
  String? _selectedPaymentPlanId;

  String? _selectedGradeName;
  String? _selectedSubjectName;
  String? _selectedTeacherName;
  String? _selectedPaymentPlanName;

  List<Map<String, dynamic>> _grades = [];
  List<Map<String, dynamic>> _subjects = [];
  List<Map<String, dynamic>> _teachers = [];
  List<Map<String, dynamic>> _paymentPlans = [];

  List<HallModel> _halls = [];
  final List<ClassSlot> _slots = [];

  bool _saving = false;
  bool _loadingHalls = true;
  bool _loadingReferenceData = true;
  String? _referenceError;

  DateTime _startDate = DateTime.now();
  DateTime? _endDate;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  String get _categoryValue => _categories[_level]!;

  List<Map<String, dynamic>> get _filteredSubjects {
    return _subjects.where((subject) {
      return subject['educationCategory'] == _categoryValue;
    }).toList();
  }

  List<Map<String, dynamic>> get _filteredTeachers {
    if (_selectedSubjectId == null) return [];

    // Find the selected subject from the Academic/Subjects API.
    final selectedSubject = _subjects.firstWhere(
      (subject) => subject['id']?.toString() == _selectedSubjectId,
      orElse: () => <String, dynamic>{},
    );

    if (selectedSubject.isEmpty) return [];

    final selectedSubjectName = selectedSubject['name']
        ?.toString()
        .trim()
        .toLowerCase();

    final filtered = _teachers.where((teacher) {
      // Only show active teachers.
      if (teacher['status'] != null &&
          teacher['status'].toString().toLowerCase() != 'active') {
        return false;
      }

      final teacherSubjects = teacher['subjects'] as List? ?? [];

      // Match by subject name and education category.
      return teacherSubjects.any((subject) {
        return subject['name']?.toString().trim().toLowerCase() ==
                selectedSubjectName &&
            subject['educationCategory'] == _categoryValue;
      });
    }).toList();

    debugPrint('Filtered Teachers Count: ${filtered.length}');

    return filtered;
  }
  // List<Map<String, dynamic>> get _filteredTeachers {
  //   if (_selectedSubjectId == null) return [];
  //   debugPrint('Selected Subject ID: $_selectedSubjectId');

  //   return _teachers.where((teacher) {
  //     if (teacher['status'] != null &&
  //         teacher['status'].toString().toLowerCase() != 'active') {
  //       return false;
  //     }

  //     final teacherSubjects = teacher['subjects'] as List? ?? [];

  //     return teacherSubjects.any((subject) {
  //       return subject['id']?.toString() == _selectedSubjectId &&
  //           subject['educationCategory'] == _categoryValue;
  //     });
  //   }).toList();

  // }

  @override
  void initState() {
    super.initState();
    _loadHalls();
    _loadReferenceData();
  }

  Future<void> _loadHalls() async {
    try {
      final halls = await HallService().getHalls(widget.instituteId);
      if (!mounted) return;

      setState(() {
        _halls = halls;
        _loadingHalls = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingHalls = false);
    }
  }

  Future<void> _loadReferenceData() async {
    setState(() {
      _loadingReferenceData = true;
      _referenceError = null;
    });

    try {
      final results = await Future.wait([
        _referenceService.getGrades(_categoryValue),
        _referenceService.getSubjects(),
        _referenceService.getTeachers(),
        _referenceService.getPaymentPlans(),
      ]);

      if (!mounted) return;

      setState(() {
        _grades = results[0];
        _subjects = results[1];
        _teachers = results[2];
        _paymentPlans = results[3];
        _loadingReferenceData = false;
      });

      // Temporary debugging messages
      debugPrint('========== REFERENCE DATA CHECK ==========');
      debugPrint('Teachers loaded: ${_teachers.length}');
      debugPrint('Subjects loaded: ${_subjects.length}');
      debugPrint('All subjects: $_subjects');

      if (_teachers.isNotEmpty) {
        debugPrint('First teacher: ${_teachers.first['fullName']}');
        debugPrint('First teacher subjects: ${_teachers.first['subjects']}');
      }
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadingReferenceData = false;
        _referenceError = error.toString();
      });
    }
  }

  Future<void> _changeLevel(String? value) async {
    if (value == null || value == _level) return;

    setState(() {
      _level = value;
      _grades = [];
      _selectedGradeId = null;
      _selectedGradeName = null;
      _selectedSubjectId = null;
      _selectedSubjectName = null;
      _selectedTeacherId = null;
      _selectedTeacherName = null;
      _loadingReferenceData = true;
      _referenceError = null;
    });

    try {
      final grades = await _referenceService.getGrades(_categoryValue);

      if (!mounted) return;

      setState(() {
        _grades = grades;
        _loadingReferenceData = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _loadingReferenceData = false;
        _referenceError = error.toString();
      });
    }
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 12, color: AppColors.authIcon),
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.profileDivider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool numeric = false,
    bool requiredField = true,
    int lines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: lines,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
      decoration: _decoration(label),
      validator: (value) {
        if (requiredField && (value == null || value.trim().isEmpty)) {
          return 'Please enter $label';
        }

        if (numeric && (int.tryParse(value ?? '') ?? 0) <= 0) {
          return 'Enter a number greater than zero';
        }

        return null;
      },
    );
  }

  Widget _stringDropdown(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: _decoration(label),
      items: options
          .map(
            (option) => DropdownMenuItem<String>(
              value: option,
              child: Text(
                option,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _apiDropdown({
    required String label,
    required String? selectedId,
    required List<Map<String, dynamic>> options,
    required String idKey,
    required String nameKey,
    required ValueChanged<Map<String, dynamic>?> onChanged,
  }) {
    final validIds = options
        .map((item) => item[idKey]?.toString())
        .whereType<String>()
        .toSet();

    final currentValue = selectedId != null && validIds.contains(selectedId)
        ? selectedId
        : null;

    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$currentValue-${options.length}'),
      initialValue: currentValue,
      isExpanded: true,
      decoration: _decoration(label),
      items: options.map((item) {
        final id = item[idKey]?.toString() ?? '';
        final name = item[nameKey]?.toString() ?? '';

        return DropdownMenuItem<String>(
          value: id,
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        );
      }).toList(),
      onChanged: (id) {
        if (id == null) {
          onChanged(null);
          return;
        }

        final selected = options.firstWhere(
          (item) => item[idKey]?.toString() == id,
        );

        onChanged(selected);
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select $label';
        }
        return null;
      },
    );
  }

  Future<void> _chooseDate({required bool isStart}) async {
    final date = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : (_endDate ?? _startDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startDate = date;
      } else {
        _endDate = date;
      }
    });
  }

  int _minutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  Future<void> _addSlot() async {
    final activeHalls = _halls
        .where((hall) => hall.status.toLowerCase() == 'active')
        .toList();

    if (activeHalls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add an active hall first.')),
      );
      return;
    }

    int weekday = 1;
    String? selectedHallId = activeHalls.first.id;

    TimeOfDay start = const TimeOfDay(hour: 16, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 18, minute: 0);

    String formatTime(TimeOfDay time) {
      return '${time.hour.toString().padLeft(2, '0')}:'
          '${time.minute.toString().padLeft(2, '0')}';
    }

    final slot = await showDialog<ClassSlot>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) {
          return AlertDialog(
            title: const Text('Add weekly slot'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: weekday,
                    decoration: const InputDecoration(labelText: 'Day'),
                    items: List.generate(
                      7,
                      (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text(_weekdays[i]),
                      ),
                    ),
                    onChanged: (value) {
                      if (value != null) update(() => weekday = value);
                    },
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: selectedHallId,
                    decoration: const InputDecoration(labelText: 'Hall'),
                    items: activeHalls.map((hall) {
                      return DropdownMenuItem<String>(
                        value: hall.id,
                        child: Text(hall.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      update(() => selectedHallId = value);
                    },
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: dialogContext,
                        initialTime: start,
                      );
                      if (picked != null) update(() => start = picked);
                    },
                    child: Text('Starts: ${start.format(context)}'),
                  ),
                  TextButton(
                    onPressed: () async {
                      final picked = await showTimePicker(
                        context: dialogContext,
                        initialTime: end,
                      );
                      if (picked != null) update(() => end = picked);
                    },
                    child: Text('Ends: ${end.format(context)}'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  if (selectedHallId == null) return;

                  final startMinutes = start.hour * 60 + start.minute;
                  final endMinutes = end.hour * 60 + end.minute;

                  if (endMinutes <= startMinutes) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('End time must be after start time.'),
                      ),
                    );
                    return;
                  }

                  final hall = activeHalls.firstWhere(
                    (h) => h.id == selectedHallId,
                  );

                  for (final existing in _slots) {
                    if (existing.hallId !=
                            _halls.indexWhere((h) => h.id == hall.id) ||
                        existing.weekday != weekday) {
                      continue;
                    }

                    final existingStart = _minutes(existing.startTime);
                    final existingEnd = _minutes(existing.endTime);

                    if (startMinutes < existingEnd &&
                        endMinutes > existingStart) {
                      showDialog<void>(
                        context: dialogContext,
                        builder: (alertContext) => AlertDialog(
                          title: const Text('Hall Schedule Conflict'),
                          content: Text(
                            '${hall.name} already has an overlapping slot '
                            'in this class.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(alertContext),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                      return;
                    }
                  }

                  try {
                    final result = await ClassApiService().checkSchedule(
                      classId: null,
                      teacherId: _selectedTeacherId,
                      maxStudents: int.parse(_capacity.text),
                      startDate: _startDate,
                      endDate: _endDate,
                      schedules: [
                        {
                          'dayOfWeek': _weekdays[weekday - 1],
                          'startTime': '${formatTime(start)}:00',
                          'endTime': '${formatTime(end)}:00',
                          'hallId': hall.id,
                        },
                      ],
                    );

                    if (!dialogContext.mounted) return;

                    if (result['ok'] != true) {
                      final conflicts = (result['conflicts'] as List? ?? [])
                          .map((item) => item.toString())
                          .join('\n');

                      showDialog<void>(
                        context: dialogContext,
                        builder: (alertContext) => AlertDialog(
                          title: const Text('Schedule Conflict'),
                          content: Text(
                            conflicts.isEmpty
                                ? 'The selected schedule is not available.'
                                : conflicts,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(alertContext),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                      return;
                    }

                    final localHallId = _halls.indexWhere(
                      (h) => h.id == hall.id,
                    );

                    if (localHallId < 0) {
                      throw Exception('Selected hall was not found.');
                    }

                    final newSlot = ClassSlot(
                      weekday: weekday,
                      startTime: formatTime(start),
                      endTime: formatTime(end),
                      hallId: localHallId,
                      hallName: hall.name,
                    );

                    Navigator.pop(dialogContext, newSlot);
                  } catch (error) {
                    if (!dialogContext.mounted) return;

                    showDialog<void>(
                      context: dialogContext,
                      builder: (alertContext) => AlertDialog(
                        title: const Text('Schedule Check Failed'),
                        content: Text(error.toString()),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(alertContext),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );

    if (slot != null && mounted) {
      setState(() => _slots.add(slot));
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    if (_slots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one weekly slot.')),
      );
      return;
    }

    if (_endDate != null && _endDate!.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date cannot be before start date.')),
      );
      return;
    }

    // Confirm that all required API IDs are selected.
    if (_selectedGradeId == null ||
        _selectedSubjectId == null ||
        _selectedPaymentPlanId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select all required details.')),
      );
      return;
    }

    String formatDate(DateTime date) {
      return '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
    }

    // Convert the selected weekly slots into the API request format.
    final schedules = _slots.map((slot) {
      if (slot.hallId < 0 || slot.hallId >= _halls.length) {
        throw Exception('Invalid hall selected for a weekly slot.');
      }

      final hall = _halls[slot.hallId];

      return {
        'dayOfWeek': _weekdays[slot.weekday - 1],
        'startTime': '${slot.startTime}:00',
        'endTime': '${slot.endTime}:00',
        'hallId': hall.id,
      };
    }).toList();

    final requestBody = {
      'name': _name.text.trim(),
      'educationCategory': _categoryValue,
      'gradeId': _selectedGradeId,
      'courseId': null,
      'subjectId': _selectedSubjectId,
      'teacherId': _selectedTeacherId,
      'paymentPlanId': _selectedPaymentPlanId,
      'maxStudents': int.parse(_capacity.text),
      'startDate': formatDate(_startDate),
      'endDate': _endDate == null ? null : formatDate(_endDate!),
      'description': _description.text.trim(),
      'schedules': schedules,
    };

    setState(() => _saving = true);

    try {
      // Create the class through the backend API.
      await ClassApiService().createClass(requestBody: requestBody);

      if (!mounted) return;

      // Refresh the class list from the backend.
      await context.read<ClassProvider>().loadClasses(widget.instituteId);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Class created successfully.')),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to save class: $error')));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  // Future<void> _save() async {
  //   if (_saving || !_formKey.currentState!.validate()) return;

  //   if (_slots.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Add at least one weekly slot.')),
  //     );
  //     return;
  //   }

  //   if (_endDate != null && _endDate!.isBefore(_startDate)) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('End date cannot be before start date.')),
  //     );
  //     return;
  //   }

  //   final item = InstituteClass(
  //     id: 0,
  //     instituteId: widget.instituteId,
  //     code: 'DEMO-${DateTime.now().millisecondsSinceEpoch}',
  //     name: _name.text.trim(),
  //     level: _level,
  //     grade: _selectedGradeName!,
  //     subject: _selectedSubjectName!,
  //     maxStudents: int.parse(_capacity.text),
  //     startDate: _startDate,
  //     endDate: _endDate,
  //     description: _description.text.trim(),
  //     paymentPlanName: _selectedPaymentPlanName!,
  //     teachers: _selectedTeacherName == null
  //         ? []
  //         : [ClassTeacher(id: 0, name: _selectedTeacherName!)],
  //     slots: List.of(_slots),
  //   );

  //   setState(() => _saving = true);

  //   try {
  //     await context.read<ClassProvider>().addClass(item);

  //     if (!mounted) return;
  //     Navigator.pop(context, true);
  //   } catch (error) {
  //     if (!mounted) return;
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text('Unable to save class: $error')));
  //   } finally {
  //     if (mounted) setState(() => _saving = false);
  //   }
  // }

  @override
  void dispose() {
    _name.dispose();
    _capacity.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        title: const Text('New class'),
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 35),
          children: [
            _field('Class name', _name),
            const SizedBox(height: 12),

            _stringDropdown(
              'Level',
              _level,
              _categories.keys.toList(),
              _changeLevel,
            ),
            const SizedBox(height: 12),

            if (_loadingReferenceData)
              const Center(child: CircularProgressIndicator())
            else if (_referenceError != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _referenceError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                  TextButton(
                    onPressed: _loadReferenceData,
                    child: const Text('Retry loading dropdowns'),
                  ),
                ],
              )
            else ...[
              _apiDropdown(
                label: 'Grade',
                selectedId: _selectedGradeId,
                options: _grades,
                idKey: 'id',
                nameKey: 'name',
                onChanged: (item) {
                  setState(() {
                    _selectedGradeId = item?['id']?.toString();
                    _selectedGradeName = item?['name']?.toString();
                  });
                },
              ),
              const SizedBox(height: 12),

              _apiDropdown(
                label: 'Subject',
                selectedId: _selectedSubjectId,
                options: _filteredSubjects,
                idKey: 'id',
                nameKey: 'name',
                onChanged: (item) {
                  setState(() {
                    _selectedSubjectId = item?['id']?.toString();
                    _selectedSubjectName = item?['name']?.toString();
                    _selectedTeacherId = null;
                    _selectedTeacherName = null;
                  });
                },
              ),
              const SizedBox(height: 12),

              _apiDropdown(
                label: 'Teacher',
                selectedId: _selectedTeacherId,
                options: _filteredTeachers,
                idKey: 'teacherId',
                nameKey: 'fullName',
                onChanged: (item) {
                  setState(() {
                    _selectedTeacherId = item?['teacherId']?.toString();
                    _selectedTeacherName = item?['fullName']?.toString();
                  });
                },
              ),
              const Padding(
                padding: EdgeInsets.only(left: 10, top: 5, bottom: 12),
                child: Text(
                  'Teacher availability will be checked across institutes.',
                  style: TextStyle(fontSize: 10, color: AppColors.authIcon),
                ),
              ),

              _apiDropdown(
                label: 'Payment plan',
                selectedId: _selectedPaymentPlanId,
                options: _paymentPlans,
                idKey: 'id',
                nameKey: 'name',
                onChanged: (item) {
                  setState(() {
                    _selectedPaymentPlanId = item?['id']?.toString();
                    _selectedPaymentPlanName = item?['name']?.toString();
                  });
                },
              ),
            ],

            const SizedBox(height: 12),
            _field('Maximum students', _capacity, numeric: true),
            const Padding(
              padding: EdgeInsets.only(left: 10, top: 5),
              child: Text(
                'Assigned halls must have enough seating capacity.',
                style: TextStyle(fontSize: 10, color: AppColors.authIcon),
              ),
            ),
            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => _chooseDate(isStart: true),
                    child: Text(
                      'Starts: ${_startDate.day}/${_startDate.month}/${_startDate.year}',
                    ),
                  ),
                ),
                Expanded(
                  child: TextButton(
                    onPressed: () => _chooseDate(isStart: false),
                    child: Text(
                      _endDate == null
                          ? 'Ends: Open-ended'
                          : 'Ends: ${_endDate!.day}/${_endDate!.month}/${_endDate!.year}',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _field(
              'Description (optional)',
              _description,
              requiredField: false,
              lines: 2,
            ),
            const SizedBox(height: 18),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Weekly schedule',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.authHeading,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _loadingHalls ? null : _addSlot,
                  icon: const Icon(Icons.add, size: 17),
                  label: const Text('Add slot'),
                ),
              ],
            ),
            const Text(
              'Add the day, time and hall of each weekly class.',
              style: TextStyle(fontSize: 11, color: AppColors.authIcon),
            ),

            for (var i = 0; i < _slots.length; i++)
              ListTile(
                title: Text(
                  '${_weekdays[_slots[i].weekday - 1]} · '
                  '${_slots[i].startTime} – ${_slots[i].endTime}',
                  style: const TextStyle(fontSize: 12),
                ),
                subtitle: Text(_slots[i].hallName),
                trailing: IconButton(
                  icon: const Icon(Icons.close, color: AppColors.primary),
                  onPressed: () => setState(() => _slots.removeAt(i)),
                ),
              ),

            const SizedBox(height: 18),
            PrimaryButton(
              text: 'Save class',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
