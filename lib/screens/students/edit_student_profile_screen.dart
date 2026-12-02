import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/student_detail_model.dart';
import '../../widgets/common/registration_form_field.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../core/services/reference_data_service.dart';
import '../../core/services/location_service.dart';
import '../../models/district_model.dart';
import '../../models/city_model.dart';
import '../../core/services/student_photo_service.dart';
import '../../core/services/student_update_service.dart';

class _EditGuardianFields {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final whatsapp = TextEditingController();
  final email = TextEditingController();
  final nic = TextEditingController();
  final occupation = TextEditingController();

  String relationship = 'Mother';

  void dispose() {
    name.dispose();
    mobile.dispose();
    whatsapp.dispose();
    email.dispose();
    nic.dispose();
    occupation.dispose();
  }
}

class EditStudentProfileScreen extends StatefulWidget {
  final StudentDetailModel student;

  const EditStudentProfileScreen({super.key, required this.student});

  @override
  State<EditStudentProfileScreen> createState() =>
      _EditStudentProfileScreenState();
}

class _EditStudentProfileScreenState extends State<EditStudentProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final List<_EditGuardianFields> _guardians = [];

  final _fee = TextEditingController();
  DateTime? _admissionDate;

  final _referenceDataService = ReferenceDataService();
  final _locationService = LocationService();

  final _studentPhotoService = StudentPhotoService();

  Uint8List? _existingPhotoBytes;
  bool _isLoadingExistingPhoto = false;

  List<Map<String, dynamic>> _apiGrades = [];
  List<DistrictModel> _apiDistricts = [];
  List<CityModel> _apiCities = [];

  String? _gradeId;
  String? _grade;
  String? _districtId;
  String? _district;
  String? _cityId;
  String? _city;

  bool _isLoadingGrades = false;
  bool _isLoadingDistricts = false;
  bool _isLoadingCities = false;

  int _gradeRequestVersion = 0;
  int _cityRequestVersion = 0;

  final _name = TextEditingController();
  final _school = TextEditingController();
  final _mobile = TextEditingController();
  final _whatsapp = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _postalCode = TextEditingController();

  String? _educationCategory;
  String? _gender;
  String? _medium;

  DateTime? _dateOfBirth;

  bool _isUploadingPhoto = false;

  XFile? _selectedPhoto;
  Uint8List? _selectedPhotoBytes;

  bool _isPickingPhoto = false;

  final _studentUpdateService = StudentUpdateService();

  bool _isSaving = false;

  String? _formatApiDate(DateTime? date) {
    if (date == null) return null;

    return DateFormat('yyyy-MM-dd').format(date);
  }

  @override
  void initState() {
    super.initState();

    final student = widget.student;

    _loadExistingPhoto();

    _name.text = student.name;
    _school.text = student.school;
    _mobile.text = student.mobile;
    _whatsapp.text = student.whatsapp;
    _email.text = student.email;
    _address.text = student.rawAddress;
    _postalCode.text = student.postalCode;

    _educationCategory = student.educationCategory;
    _gender = student.gender;
    _medium = student.medium;

    _gradeId = student.gradeId;
    _districtId = student.districtId;
    _cityId = student.cityId;

    _grade = student.instituteRegistration.grade;
    _district = student.districtName;
    _city = student.cityName;

    try {
      _dateOfBirth = DateFormat(
        'dd MMM yyyy',
        'en_US',
      ).parseStrict(student.dateOfBirth);
    } catch (_) {
      _dateOfBirth = null;
    }

    _loadGrades(preserveSelection: true);
    _loadDistricts();
    _loadCities(student.districtId, preserveSelection: true);

    // Admission details
    _fee.text = student.instituteRegistration.registrationFeePaid.toString();

    _admissionDate = student.instituteRegistration.admissionDate;

    // Existing guardians
    for (final guardian in student.guardians) {
      final fields = _EditGuardianFields();

      fields.name.text = guardian.name;
      fields.mobile.text = guardian.mobile;
      fields.whatsapp.text = guardian.whatsapp;
      fields.email.text = guardian.email;
      fields.nic.text = guardian.nic;
      fields.occupation.text = guardian.occupation;
      fields.relationship = guardian.relationship;

      _guardians.add(fields);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _school.dispose();
    _mobile.dispose();
    _whatsapp.dispose();
    _email.dispose();
    _address.dispose();
    _postalCode.dispose();
    _fee.dispose();

    for (final guardian in _guardians) {
      guardian.dispose();
    }
    super.dispose();
  }

  bool _validateStudentUpdate() {
    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canEditModule('Students')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to edit students.'),
        ),
      );
      return false;
    }

    if (widget.student.canEditProfile != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to edit this student.'),
        ),
      );
      return false;
    }

    if (!_formKey.currentState!.validate()) {
      return false;
    }
    if (!_formKey.currentState!.validate()) {
      return false;
    }

    if (_dateOfBirth == null || _admissionDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete the required dates.')),
      );
      return false;
    }

    if (_educationCategory == null ||
        _educationCategory!.isEmpty ||
        _gender == null ||
        _gradeId == null ||
        _districtId == null ||
        _cityId == null ||
        _medium == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required selections.'),
        ),
      );
      return false;
    }

    return true;
  }

  Map<String, dynamic> _buildStudentUpdateData() {
    final student = widget.student;

    return {
      'studentId': student.studentUuid,
      'fullName': _name.text.trim(),
      'educationCategory': _educationCategory,
      'dateOfBirth': _formatApiDate(_dateOfBirth),
      'gender': _gender,
      'gradeId': _gradeId,
      'medium': _medium,
      'schoolName': _school.text.trim(),

      'stream': null,
      'higherCourseType': null,
      'ageGroup': null,

      // Medical information.
      'bloodGroup': student.bloodGroup,
      'allergies': student.allergies,
      'medicalConditions': student.medicalConditions,
      'specialCareNotes': student.specialCareNotes,

      // Contact details.
      'mobile': _mobile.text.trim(),
      'whatsAppNo': _whatsapp.text.trim(),
      'email': _email.text.trim(),
      'nic': null,
      'address': _address.text.trim(),
      'postalCode': _postalCode.text.trim(),
      'districtId': _districtId,
      'cityId': _cityId,

      // Admission details.
      'admissionDate': _formatApiDate(_admissionDate),
      'registrationFee': double.tryParse(_fee.text.trim()),

      // Guardian information
      'sendCredentialsBySms': false,
    };
  }

  Future<void> _pickProfilePhoto() async {
    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canEditModule('Students') ||
        widget.student.canEditProfile != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You do not have permission to update this student photo.',
          ),
        ),
      );
      return;
    }
    if (_isPickingPhoto) return;

    setState(() => _isPickingPhoto = true);

    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1000,
      );

      if (photo == null) return;

      final bytes = await photo.readAsBytes();

      if (bytes.length > 5 * 1024 * 1024) {
        throw Exception('Photo must be smaller than 5 MB.');
      }

      final extension = photo.name.split('.').last.toLowerCase();

      if (!['jpg', 'jpeg', 'png', 'webp'].contains(extension)) {
        throw Exception('Select a JPG, PNG, or WebP image.');
      }

      if (!mounted) return;

      setState(() {
        _selectedPhoto = photo;
        _selectedPhotoBytes = bytes;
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
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  Widget _buildProfilePhoto() {
    return Column(
      children: [
        Center(
          child: InkWell(
            onTap: _isPickingPhoto ? null : _pickProfilePhoto,
            borderRadius: BorderRadius.circular(50),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.moduleIconBackground,
                  backgroundImage: _selectedPhotoBytes != null
                      ? MemoryImage(_selectedPhotoBytes!)
                      : _existingPhotoBytes != null
                      ? MemoryImage(_existingPhotoBytes!)
                      : null,
                  child:
                      _selectedPhotoBytes == null && _existingPhotoBytes == null
                      ? _isLoadingExistingPhoto
                            ? const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              )
                            : const Icon(
                                Icons.person_outline,
                                size: 40,
                                color: AppColors.authHeading,
                              )
                      : null,
                ),

                Positioned(
                  right: -2,
                  bottom: -2,
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: AppColors.primary,
                    child: _isPickingPhoto
                        ? const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.camera_alt,
                            size: 14,
                            color: Colors.white,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tap to change profile photo',
          style: TextStyle(fontSize: 11, color: AppColors.authIcon),
        ),

        const SizedBox(height: 10),

        if (_selectedPhoto != null)
          TextButton.icon(
            onPressed: _isUploadingPhoto ? null : _uploadSelectedPhoto,
            icon: _isUploadingPhoto
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined),
            label: Text(_isUploadingPhoto ? 'Uploading...' : 'Upload Photo'),
          ),
      ],
    );
  }

  Future<void> _loadExistingPhoto() async {
    final photoPath = widget.student.profileImagePath;

    if (photoPath == null || photoPath.trim().isEmpty) {
      return;
    }

    setState(() => _isLoadingExistingPhoto = true);

    try {
      final bytes = await _studentPhotoService.getStudentPhoto(photoPath);

      if (!mounted) return;

      setState(() {
        _existingPhotoBytes = bytes;
      });
    } catch (error) {
      debugPrint('Unable to load student photo: $error');
    } finally {
      if (mounted) {
        setState(() => _isLoadingExistingPhoto = false);
      }
    }
  }

  Future<void> _uploadSelectedPhoto() async {
    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canEditModule('Students') ||
        widget.student.canEditProfile != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You do not have permission to update this student photo.',
          ),
        ),
      );
      return;
    }
    debugPrint('UPLOAD PHOTO BUTTON CLICKED');

    if (_selectedPhoto == null || _isUploadingPhoto) {
      debugPrint('Upload stopped: no photo selected or upload in progress.');
      return;
    }

    debugPrint('Starting student photo upload API...');

    setState(() => _isUploadingPhoto = true);

    try {
      final newPhotoPath = await _studentPhotoService.uploadStudentPhoto(
        studentId: widget.student.studentUuid,
        photo: _selectedPhoto!,
      );

      if (!mounted) return;

      setState(() {
        _existingPhotoBytes = _selectedPhotoBytes;
        _selectedPhoto = null;
        _selectedPhotoBytes = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Student profile photo updated successfully.'),
        ),
      );

      debugPrint('New student photo path: $newPhotoPath');
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
      }
    }
  }

  Future<void> _loadGrades({bool preserveSelection = false}) async {
    final requestVersion = ++_gradeRequestVersion;
    final category = _educationCategory;

    if (!preserveSelection) {
      _gradeId = null;
      _grade = null;
    }

    setState(() {
      _apiGrades = [];
      _isLoadingGrades = true;
    });

    try {
      if (category == null || category.isEmpty) {
        throw Exception('Select an education category.');
      }

      final grades = await _referenceDataService.getGrades(category);

      if (!mounted || requestVersion != _gradeRequestVersion) return;

      setState(() {
        _apiGrades = grades;

        final selected = grades.where(
          (grade) => grade['id']?.toString() == _gradeId,
        );

        if (selected.isNotEmpty) {
          _grade = selected.first['name']?.toString();
        } else {
          _grade = null;
          _gradeId = null;
        }
      });
    } catch (error) {
      if (!mounted || requestVersion != _gradeRequestVersion) return;

      debugPrint('Unable to load grades: $error');

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to load grades.')));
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

        final selected = districts.where(
          (district) => district.id == _districtId,
        );

        if (selected.isNotEmpty) {
          _district = selected.first.name;
        } else {
          _district = null;
        }
      });
    } catch (error) {
      if (!mounted) return;

      debugPrint('Unable to load districts: $error');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to load districts.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingDistricts = false);
      }
    }
  }

  Future<void> _loadCities(
    String districtId, {
    bool preserveSelection = false,
  }) async {
    final requestVersion = ++_cityRequestVersion;

    if (!preserveSelection) {
      _cityId = null;
      _city = null;
    }

    setState(() {
      _apiCities = [];
      _isLoadingCities = true;
    });

    try {
      final cities = await _locationService.getCities(districtId);

      if (!mounted || requestVersion != _cityRequestVersion) return;

      setState(() {
        _apiCities = cities;

        final selected = cities.where((city) => city.id == _cityId);

        if (selected.isNotEmpty) {
          _city = selected.first.name;
        } else {
          _city = null;
          _cityId = null;
        }
      });
    } catch (error) {
      if (!mounted || requestVersion != _cityRequestVersion) return;

      debugPrint('Unable to load cities: $error');

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to load cities.')));
    } finally {
      if (mounted && requestVersion == _cityRequestVersion) {
        setState(() => _isLoadingCities = false);
      }
    }
  }

  Widget _sectionTitle(String title) {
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

  Future<void> _pickDateOfBirth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(2010),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null && mounted) {
      setState(() => _dateOfBirth = picked);
    }
  }

  Widget _guardianEditor(_EditGuardianFields guardian, int index) {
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
              setState(() {
                guardian.relationship = value ?? 'Guardian';
              });
            },
          ),

          const SizedBox(height: 8),

          RegistrationTextField(
            hint: 'Guardian mobile',
            icon: Icons.phone_outlined,
            controller: guardian.mobile,
            keyboardType: TextInputType.phone,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter guardian mobile'
                : null,
          ),

          const SizedBox(height: 8),

          RegistrationTextField(
            hint: 'Guardian WhatsApp number',
            icon: Icons.message_outlined,
            controller: guardian.whatsapp,
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 8),

          RegistrationTextField(
            hint: 'Guardian email',
            icon: Icons.email_outlined,
            controller: guardian.email,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 8),

          RegistrationTextField(
            hint: 'Guardian NIC',
            icon: Icons.badge_outlined,
            controller: guardian.nic,
          ),

          const SizedBox(height: 8),

          RegistrationTextField(
            hint: 'Occupation',
            icon: Icons.work_outline,
            controller: guardian.occupation,
          ),
        ],
      ),
    );
  }

  Future<void> _saveStudentChanges() async {
    if (_isSaving || _isUploadingPhoto) return;

    if (!_validateStudentUpdate()) return;

    setState(() => _isSaving = true);

    try {
      final studentData = _buildStudentUpdateData();

      await _studentUpdateService.updateStudent(studentData: studentData);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF2EAD67),
                  size: 55,
                ),
                SizedBox(height: 12),
                Text(
                  'Update Successful',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
              ],
            ),
            content: const Text(
              'Student details have been updated successfully.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.authIcon),
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('OK'),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      // Return to Student Details and refresh.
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
        setState(() => _isSaving = false);
      }
    }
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
          'Edit Student Profile',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            _sectionTitle('Student Information'),

            _buildProfilePhoto(),

            const SizedBox(height: 16),

            RegistrationTextField(
              hint: 'Full name',
              icon: Icons.person_outline,
              controller: _name,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter student name'
                  : null,
            ),

            const SizedBox(height: 10),

            RegistrationDropdown(
              hint: 'Education level',
              value: _educationCategory,
              items: const [
                'Nursery',
                'Primary',
                'Secondary',
                'AdvancedLevel',
                'Higher',
              ],
              onChanged: (value) {
                if (value == _educationCategory) return;

                setState(() {
                  _educationCategory = value;
                });

                _loadGrades();
              },
            ),

            const SizedBox(height: 10),

            ListTile(
              tileColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
              ),
              title: Text(
                _dateOfBirth == null
                    ? 'Select date of birth'
                    : DateFormat('MMM d, yyyy').format(_dateOfBirth!),
                style: const TextStyle(fontSize: 12),
              ),
              onTap: _pickDateOfBirth,
            ),

            const SizedBox(height: 10),

            RegistrationDropdown(
              hint: 'Gender',
              value: _gender,
              items: const ['Female', 'Male', 'Other'],
              onChanged: (value) {
                setState(() => _gender = value);
              },
            ),

            _sectionTitle('School Information'),

            const SizedBox(height: 10),

            if (_isLoadingGrades)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              RegistrationDropdown(
                hint: 'Grade',
                value: _grade,
                items: _apiGrades
                    .map((grade) => grade['name'].toString())
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;

                  final selectedGrade = _apiGrades.firstWhere(
                    (grade) => grade['name'] == value,
                  );

                  setState(() {
                    _grade = value;
                    _gradeId = selectedGrade['id'].toString();
                  });
                },
              ),

            RegistrationDropdown(
              hint: 'Medium',
              value: _medium,
              items: const ['Sinhala', 'Tamil', 'English'],
              onChanged: (value) {
                setState(() => _medium = value);
              },
            ),

            const SizedBox(height: 10),

            RegistrationTextField(
              hint: 'School name',
              icon: Icons.school_outlined,
              controller: _school,
            ),

            _sectionTitle('Contact Information'),

            RegistrationTextField(
              hint: 'Mobile number',
              icon: Icons.phone_android_outlined,
              controller: _mobile,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 10),

            RegistrationTextField(
              hint: 'WhatsApp number',
              icon: Icons.message_outlined,
              controller: _whatsapp,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 10),

            RegistrationTextField(
              hint: 'Email',
              icon: Icons.mail_outline,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 10),

            RegistrationTextField(
              hint: 'Address',
              icon: Icons.home_outlined,
              controller: _address,
            ),

            const SizedBox(height: 10),

            RegistrationTextField(
              hint: 'Postal code',
              icon: Icons.location_on_outlined,
              controller: _postalCode,
            ),

            const SizedBox(height: 10),

            if (_isLoadingDistricts)
              const Center(child: CircularProgressIndicator())
            else
              RegistrationDropdown(
                hint: 'District',
                value: _district,
                items: _apiDistricts.map((district) => district.name).toList(),
                icon: Icons.map_outlined,
                onChanged: (value) {
                  if (value == null) return;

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

            const SizedBox(height: 10),

            if (_isLoadingCities)
              const Center(child: CircularProgressIndicator())
            else
              RegistrationDropdown(
                hint: 'City / town',
                value: _city,
                items: _apiCities.map((city) => city.name).toList(),
                icon: Icons.location_city_outlined,
                onChanged: (value) {
                  if (value == null) return;

                  final selectedCity = _apiCities.firstWhere(
                    (city) => city.name == value,
                  );

                  setState(() {
                    _city = selectedCity.name;
                    _cityId = selectedCity.id;
                  });
                },
              ),

            _sectionTitle('Parents / Guardians'),

            ..._guardians.asMap().entries.map(
              (entry) => _guardianEditor(entry.value, entry.key),
            ),

            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    _guardians.add(_EditGuardianFields());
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

            _sectionTitle('Admission Details'),

            ListTile(
              tileColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.primary,
              ),
              title: Text(
                _admissionDate == null
                    ? 'Select admission date'
                    : DateFormat('MMM d, yyyy').format(_admissionDate!),
                style: const TextStyle(fontSize: 12),
              ),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _admissionDate ?? DateTime.now(),
                  firstDate: DateTime(1950),
                  lastDate: DateTime.now(),
                );

                if (picked != null && mounted) {
                  setState(() => _admissionDate = picked);
                }
              },
            ),

            const SizedBox(height: 10),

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

            const SizedBox(height: 24),

            PrimaryButton(
              text: 'Save Changes',
              icon: Icons.save_outlined,
              isLoading: _isSaving,
              onPressed: _isSaving || _isUploadingPhoto
                  ? null
                  : _saveStudentChanges,
            ),
          ],
        ),
      ),
    );
  }
}
