import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/services/student_registration_service.dart';
import '../../models/student_registration_model.dart';
import '../../widgets/common/registration_form_field.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../core/services/reference_data_service.dart';
import '../../core/services/location_service.dart';
import '../../models/district_model.dart';
import '../../models/city_model.dart';
import '../../models/student_registration_result.dart';

class RegisterStudentFormScreen extends StatefulWidget {
  final int instituteId;

  const RegisterStudentFormScreen({super.key, required this.instituteId});

  @override
  State<RegisterStudentFormScreen> createState() =>
      _RegisterStudentFormScreenState();
}

class _GuardianFields {
  final name = TextEditingController();
  final mobile = TextEditingController();
  String relationship = 'Mother';

  void dispose() {
    name.dispose();
    mobile.dispose();
  }
}

class _RegisterStudentFormScreenState extends State<RegisterStudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = StudentRegistrationService();

  final _referenceDataService = ReferenceDataService();

  List<Map<String, dynamic>> _apiGrades = [];

  bool _isLoadingGrades = false;
  String? _gradeId;
  int _gradeRequestVersion = 0;

  final _locationService = LocationService();

  List<DistrictModel> _apiDistricts = [];
  List<CityModel> _apiCities = [];

  String? _districtId;
  String? _cityId;
  String? _city;

  bool _isLoadingDistricts = false;
  bool _isLoadingCities = false;

  int _cityRequestVersion = 0;

  final _name = TextEditingController();
  final _school = TextEditingController();
  final _mobile = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _fee = TextEditingController();

  final List<_GuardianFields> _guardians = [];

  String? _educationLevel = 'Secondary (Grade 6–11)';
  String? _gender;
  String? _grade;
  String? _medium = 'Sinhala';
  String? _district;
  // String? _city;

  DateTime? _dateOfBirth;
  DateTime _admissionDate = DateTime.now();

  bool _sendSms = true;
  bool _isSubmitting = false;
  XFile? _profilePhoto;

  Future<void> _loadGrades() async {
    final requestVersion = ++_gradeRequestVersion;
    final category = _getEducationCategory(_educationLevel);

    setState(() {
      _grade = null;
      _gradeId = null;
      _apiGrades = [];
      _isLoadingGrades = category != null;
    });

    if (category == null) return;

    try {
      final grades = await _referenceDataService.getGrades(category);

      if (!mounted || requestVersion != _gradeRequestVersion) return;

      setState(() {
        _apiGrades = grades;
      });
    } catch (error) {
      if (!mounted || requestVersion != _gradeRequestVersion) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted && requestVersion == _gradeRequestVersion) {
        setState(() => _isLoadingGrades = false);
      }
    }
  }

  Future<void> _loadDistricts() async {
    setState(() => _isLoadingDistricts = true);

    try {
      final districts = await _locationService.getDistricts();

      if (!mounted) return;

      setState(() {
        _apiDistricts = districts;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingDistricts = false);
      }
    }
  }

  Future<void> _loadCities(String districtId) async {
    final requestVersion = ++_cityRequestVersion;

    setState(() {
      _city = null;
      _cityId = null;
      _apiCities = [];
      _isLoadingCities = true;
    });

    try {
      final cities = await _locationService.getCities(districtId);

      if (!mounted || requestVersion != _cityRequestVersion) return;

      setState(() {
        _apiCities = cities;
      });
    } catch (error) {
      if (!mounted || requestVersion != _cityRequestVersion) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted && requestVersion == _cityRequestVersion) {
        setState(() => _isLoadingCities = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadGrades();
    _loadDistricts();
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _school,
      _mobile,
      _whatsapp,
      _email,
      _address,
      _fee,
    ]) {
      controller.dispose();
    }

    for (final guardian in _guardians) {
      guardian.dispose();
    }

    super.dispose();
  }

  String? _getEducationCategory(String? level) {
    switch (level) {
      case 'Early Childhood (Nursery)':
        return 'Nursery';

      case 'Primary (Grade 1–5)':
        return 'Primary';

      case 'Secondary (Grade 6–11)':
        return 'Secondary';

      case 'Advanced Level (Grade 12–13)':
        return 'AdvancedLevel';

      case 'Higher Education (University / College)':
        return 'Higher';

      default:
        return null;
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1000,
      );

      if (photo != null && mounted) {
        setState(() => _profilePhoto = photo);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to select profile photo.')),
      );
    }
  }

  Future<void> _pickDate({required bool admission}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: admission
          ? _admissionDate
          : (_dateOfBirth ?? DateTime(2010)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (admission) {
        _admissionDate = picked;
      } else {
        _dateOfBirth = picked;

        // TO DO: Add institute-approved grade calculation.
        // Keep manual grade selection available.
      }
    });
  }

  Widget _sectionHeading(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.authHeading,
        ),
      ),
    );
  }

  Widget _smallLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 10, color: AppColors.authIcon),
      ),
    );
  }

  Widget _dateField({
    required String hint,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 49,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.profileDivider),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month_outlined,
              size: 19,
              color: AppColors.authIcon,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value == null ? hint : DateFormat('MMM d, yyyy').format(value),
                style: TextStyle(
                  fontSize: 12,
                  color: value == null
                      ? AppColors.authIcon
                      : AppColors.authHeading,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guardianEditor(_GuardianFields guardian, int index) {
    return Container(
      key: ObjectKey(guardian),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Parent / guardian ${index + 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() => _guardians.remove(guardian));
                  // Dispose after the widget has been removed.
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => guardian.dispose(),
                  );
                },
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.authIcon,
                ),
              ),
            ],
          ),
          RegistrationTextField(
            hint: 'Guardian full name',
            icon: Icons.person_outline,
            controller: guardian.name,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter guardian name'
                : null,
          ),
          const SizedBox(height: 8),
          RegistrationDropdown(
            hint: 'Relationship',
            value: guardian.relationship,
            items: const ['Mother', 'Father', 'Guardian', 'Other'],
            onChanged: (value) {
              setState(() => guardian.relationship = value ?? 'Guardian');
            },
          ),
          const SizedBox(height: 8),
          RegistrationTextField(
            hint: 'Guardian mobile',
            icon: Icons.phone_outlined,
            controller: guardian.mobile,
            keyboardType: TextInputType.phone,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter guardian mobile';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Future<void> _registerStudent() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select date of birth.')),
      );
      return;
    }

    if (_gender == null ||
        _gradeId == null ||
        _districtId == null ||
        _cityId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete the required selections.'),
        ),
      );
      return;
    }

    if (_getEducationCategory(_educationLevel) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a supported education level.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final input = StudentRegistrationInput(
        instituteId: widget.instituteId,
        fullName: _name.text.trim(),
        educationLevel: _educationLevel!,
        dateOfBirth: _dateOfBirth!,
        gender: _gender!,
        gradeId: _gradeId!,
        medium: _medium!,
        schoolName: _school.text.trim(),
        mobile: _mobile.text.trim(),
        whatsapp: _whatsapp.text.trim(),
        email: _email.text.trim(),
        address: _address.text.trim(),
        districtId: _districtId!,
        cityId: _cityId!,
        admissionDate: _admissionDate,
        registrationFee: _fee.text.trim().isEmpty
            ? null
            : double.parse(_fee.text.trim()),
        sendLoginSms: _sendSms,
        guardians: [
          for (var i = 0; i < _guardians.length; i++)
            StudentGuardianInput(
              name: _guardians[i].name.text.trim(),
              relationship: _guardians[i].relationship,
              mobile: _guardians[i].mobile.text.trim(),
              isPrimary: i == 0,
              isEmergency: i == 0,
            ),
        ],
      );

      final StudentRegistrationResult result = await _service.registerStudent(
        input,
      );

      if (!mounted) return;

      await _showRegistrationSuccess(result);

      if (!mounted) return;

      // Return true to indicate a student was successfully created.
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _showRegistrationSuccess(
    StudentRegistrationResult result,
  ) async {
    bool passwordVisible = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final password = result.temporaryPassword;

            return AlertDialog(
              title: const Text('Student registered successfully'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.message),
                    const SizedBox(height: 16),

                    const Text(
                      'Username',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SelectableText(result.username),

                    if (password != null && password.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text(
                        'Temporary password',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: SelectableText(
                              passwordVisible ? password : '••••••••••',
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              passwordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setDialogState(() {
                                passwordVisible = !passwordVisible;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'This password may only be shown once. '
                        'Make sure the student receives it securely.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],

                    const SizedBox(height: 12),

                    Text(
                      result.smsQueued
                          ? 'SMS queued for delivery.'
                          : 'SMS was not queued.',
                    ),

                    if (result.isExistingAccount)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text(
                          'This student already has an existing account.',
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Done'),
                ),
              ],
            );
          },
        );
      },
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
        title: const Text(
          'Register student',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            _sectionHeading('Student'),

            Center(
              child: InkWell(
                onTap: _pickPhoto,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: AppColors.moduleIconBackground,
                      backgroundImage: _profilePhoto == null
                          ? null
                          : FileImage(File(_profilePhoto!.path)),
                      child: _profilePhoto == null
                          ? const Text(
                              '?',
                              style: TextStyle(
                                color: AppColors.authHeading,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: AppColors.primary,
                        child: const Icon(
                          Icons.camera_alt,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            const Center(
              child: Text(
                'Profile photo',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: AppColors.authIcon),
              ),
            ),

            const SizedBox(height: 12),

            RegistrationTextField(
              hint: 'Full name',
              icon: Icons.person_outline,
              controller: _name,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter student full name'
                  : null,
            ),

            const SizedBox(height: 8),
            _smallLabel('Education level'),

            RegistrationDropdown(
              hint: 'Education level',
              value: _educationLevel,
              items: const [
                'Early Childhood (Nursery)',
                'Primary (Grade 1–5)',
                'Secondary (Grade 6–11)',
                'Advanced Level (Grade 12–13)',
                'Higher Education (University / College)',
                'Other',
              ],
              onChanged: (value) {
                setState(() {
                  _educationLevel = value;
                });

                _loadGrades();
              },
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: _dateField(
                    hint: 'Date of birth',
                    value: _dateOfBirth,
                    onTap: () => _pickDate(admission: false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RegistrationDropdown(
                    hint: 'Gender',
                    value: _gender,
                    items: const ['Female', 'Male', 'Other'],
                    onChanged: (value) {
                      setState(() => _gender = value);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // RegistrationDropdown(
            //   hint: 'Grade',
            //   value: _grade,
            //   items: _grades,
            //   onChanged: (value) {
            //     setState(() => _grade = value);
            //   },
            // ),
            if (_isLoadingGrades)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              RegistrationDropdown(
                hint: 'Grade',
                value: _grade,
                items: _apiGrades
                    .map((grade) => grade['name'].toString())
                    .toList(),
                onChanged: (value) {
                  final selectedGrade = _apiGrades.firstWhere(
                    (grade) => grade['name'] == value,
                  );

                  setState(() {
                    _grade = value;
                    _gradeId = selectedGrade['id'].toString();
                  });
                },
              ),

            const Padding(
              padding: EdgeInsets.fromLTRB(12, 5, 0, 0),
              child: Text(
                'Calculated from date of birth; change if needed',
                style: TextStyle(fontSize: 10, color: AppColors.authIcon),
              ),
            ),

            _sectionHeading('School'),
            _smallLabel('Medium'),

            RegistrationDropdown(
              hint: 'Medium',
              value: _medium,
              items: const ['Sinhala', 'Tamil', 'English'],
              onChanged: (value) {
                setState(() => _medium = value);
              },
            ),

            const SizedBox(height: 8),

            RegistrationTextField(
              hint: 'School name',
              icon: Icons.school_outlined,
              controller: _school,
            ),

            _sectionHeading('Contact'),

            RegistrationTextField(
              hint: 'Student mobile (optional for children)',
              icon: Icons.phone_android_outlined,
              controller: _mobile,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 8),

            RegistrationTextField(
              hint: 'WhatsApp number',
              icon: Icons.message_outlined,
              controller: _whatsapp,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 8),

            RegistrationTextField(
              hint: 'Email',
              icon: Icons.mail_outline,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isNotEmpty && !text.contains('@')) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),

            const SizedBox(height: 8),

            RegistrationTextField(
              hint: 'Address',
              icon: Icons.home_work_outlined,
              controller: _address,
            ),

            const SizedBox(height: 8),

            // RegistrationDropdown(
            //   hint: 'District',
            //   value: _district,
            //   items: _districts,
            //   icon: Icons.map_outlined,
            //   onChanged: (value) {
            //     setState(() {
            //       _district = value;
            //       // _city = null;
            //     });
            //   },
            // ),
            if (_isLoadingDistricts)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              RegistrationDropdown(
                hint: 'District',
                value: _district,
                items: _apiDistricts.map((district) => district.name).toList(),
                icon: Icons.map_outlined,
                onChanged: (value) {
                  final selectedDistrict = _apiDistricts.firstWhere(
                    (district) => district.name == value,
                  );

                  setState(() {
                    _district = selectedDistrict.name;
                    _districtId = selectedDistrict.id;
                  });

                  _loadCities(selectedDistrict.id);
                },
              ),

            const SizedBox(height: 8),

            // Temporary city selection. Replace with district-based
            // cities from backend/reference data later.
            // RegistrationTextField(
            //   hint: 'City / town',
            //   icon: Icons.location_city_outlined,
            //   controller: _cityController,
            // ),
            if (_isLoadingCities)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              RegistrationDropdown(
                hint: 'City / town',
                value: _city,
                items: _apiCities.map((city) => city.name).toList(),
                icon: Icons.location_city_outlined,
                onChanged: (value) {
                  if (_districtId == null || value == null) return;

                  final selectedCity = _apiCities.firstWhere(
                    (city) => city.name == value,
                  );

                  setState(() {
                    _city = selectedCity.name;
                    _cityId = selectedCity.id;
                  });
                },
              ),

            _sectionHeading('Parents / guardians'),

            ..._guardians.asMap().entries.map(
              (entry) => _guardianEditor(entry.value, entry.key),
            ),

            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _guardians.add(_GuardianFields());
                  });
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Add parent / guardian',
                  style: TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
            ),

            _sectionHeading('Admission'),
            _smallLabel('Admission date'),

            _dateField(
              hint: 'Admission date',
              value: _admissionDate,
              onTap: () => _pickDate(admission: true),
            ),

            const SizedBox(height: 8),

            RegistrationTextField(
              hint: 'Registration fee (LKR)',
              icon: Icons.payments_outlined,
              controller: _fee,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return null;
                }

                final fee = double.tryParse(value.trim());

                if (fee == null || !fee.isFinite || fee < 0) {
                  return 'Enter a valid registration fee';
                }

                return null;
              },
            ),

            const Padding(
              padding: EdgeInsets.fromLTRB(12, 5, 0, 0),
              child: Text(
                "Leave empty to use the institute's default fee",
                style: TextStyle(fontSize: 10, color: AppColors.authIcon),
              ),
            ),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Send login details by SMS',
                style: TextStyle(fontSize: 12, color: AppColors.authHeading),
              ),
              activeThumbColor: AppColors.primary,
              value: _sendSms,
              onChanged: (value) {
                setState(() => _sendSms = value);
              },
            ),

            const SizedBox(height: 20),

            PrimaryButton(
              text: 'Register student',
              icon: Icons.person_add_alt_1,
              isLoading: _isSubmitting,
              onPressed: _registerStudent,
            ),
          ],
        ),
      ),
    );
  }
}
