import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/teacher_registration_service.dart';
import '../../models/teacher_registration_model.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/privacy_setting_tile.dart';
import '../../core/services/location_service.dart';
import '../../models/district_model.dart';
import '../../models/city_model.dart';
import '../../core/services/profile_service.dart';
import '../../models/master_subject_model.dart';
import '../../providers/master_subject_provider.dart';

// import 'dart:typed_data';

class RegisterTeacherFormScreen extends StatefulWidget {
  final int instituteId;

  const RegisterTeacherFormScreen({super.key, required this.instituteId});

  @override
  State<RegisterTeacherFormScreen> createState() =>
      _RegisterTeacherFormScreenState();
}

class _RegisterTeacherFormScreenState extends State<RegisterTeacherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = TeacherRegistrationService();
  final _imagePicker = ImagePicker();
  final _nameController = TextEditingController();
  final _nicController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _qualificationsController = TextEditingController();
  final _aboutController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _locationService = LocationService();
  final List<MasterSubjectModel> _selectedSubjects = [];
  final ProfileService _profileService = ProfileService();

  List<DistrictModel> _apiDistricts = [];
  List<CityModel> _apiCities = [];
  String? _districtId;
  String? _cityId;
  XFile? _photo;
  bool _publishMobile = false;
  bool _publishAddress = false;
  bool _sendLoginSms = true;
  bool _isSubmitting = false;
  bool _isLoadingDistricts = false;
  bool _isLoadingCities = false;
  // bool _isLoadingPhoto = false;
  int _cityRequestVersion = 0;
  //  Uint8List? _profileImageBytes;
  // Uint8List? _selectedImageBytes;
  Uint8List? _selectedImageBytes;

  @override
  void initState() {
    super.initState();

    _loadDistricts();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MasterSubjectProvider>().loadMasterSubjects();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _qualificationsController.dispose();
    _aboutController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _showSuccessDialog({
    required String username,
    required String temporaryPassword,
  }) async {
    final credentials =
        'Username: $username\n'
        'Temporary Password: $temporaryPassword';

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 60),
          title: const Text('Teacher Registered'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('The teacher has been registered successfully.'),
              const SizedBox(height: 18),
              const Text(
                'Login credentials',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              SelectableText('Username: $username'),
              const SizedBox(height: 8),
              SelectableText('Temporary Password: $temporaryPassword'),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: credentials));

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Credentials copied successfully.'),
                  ),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy credentials'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext); // Close dialog.
                Navigator.pop(context, true); // Return to FindTeacherScreen.
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showErrorDialog(String message) async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: const Icon(Icons.error_outline, color: Colors.red, size: 60),
          title: const Text('Registration Failed'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickPhoto() async {
    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canCreateModule('Teachers')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to register teachers.'),
        ),
      );
      return;
    }
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1000,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();

        if (!mounted) return;

        setState(() {
          _photo = photo;
          _selectedImageBytes = bytes;
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to select profile photo.')),
      );
    }
  }

  Future<void> _addSubject() async {
    final provider = context.read<MasterSubjectProvider>();

    final remaining = provider.subjects.where((subject) {
      return !_selectedSubjects.any((e) => e.id == subject.id);
    }).toList();

    final selected = await showModalBottomSheet<MasterSubjectModel>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        String query = '';

        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtered = remaining
                .where(
                  (subject) =>
                      subject.name.toLowerCase().contains(query.toLowerCase()),
                )
                .toList();

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  20,
                  16,
                  MediaQuery.viewInsetsOf(context).bottom + 16,
                ),
                child: SizedBox(
                  height: 380,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select subject',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: true,
                        onChanged: (value) {
                          setSheetState(() => query = value);
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search subjects',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(child: Text('No subjects available'))
                            : ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final subject = filtered[index];

                                  return ListTile(
                                    title: Text(subject.name),
                                    onTap: () {
                                      Navigator.pop(sheetContext, subject);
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
        );
      },
    );

    if (!mounted || selected == null) return;

    setState(() {
      if (!_selectedSubjects.any((e) => e.id == selected.id)) {
        _selectedSubjects.add(selected);
      }
    });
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
      });
    } catch (error) {
      if (!mounted || requestVersion != _cityRequestVersion) return;
      debugPrint('Unable to load cities: $error');

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to load cities.')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCities = false;
        });
      }
    }
  }

  Future<void> _registerTeacher() async {
    final permissions = context.read<SelectedInstituteProvider>();

    if (!permissions.canCreateModule('Teachers')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You do not have permission to register teachers.'),
        ),
      );
      return;
    }

    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedSubjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one subject.')),
      );
      return;
    }

    final input = TeacherRegistrationModel(
      instituteId: widget.instituteId,
      fullName: _nameController.text.trim(),
      nic: _nicController.text.trim(),
      mobile: _mobileController.text.trim(),
      email: _emailController.text.trim(),
      qualifications: _qualificationsController.text.trim(),
      bio: _aboutController.text.trim(),
      address: _addressController.text.trim(),
      postalCode: _postalCodeController.text.trim(),
      districtId: _districtId!,
      cityId: _cityId!,
      publishMobile: _publishMobile,
      publishAddress: _publishAddress,
      masterSubjectIds: _selectedSubjects.map((e) => e.id).toList(),
      sendCredentialsBySms: _sendLoginSms,
      profileImagePath: _photo?.path,
    );

    setState(() => _isSubmitting = true);

    try {
      final result = await _service.registerTeacher(input);

      final teacherId = result['id']?.toString() ?? '';
      final username = result['username']?.toString() ?? '';
      final temporaryPassword = result['temporaryPassword']?.toString() ?? '';

      if (teacherId.isEmpty) {
        throw Exception('Teacher ID was not returned.');
      }

      if (_photo != null) {
        await _profileService.uploadTeacherPhoto(
          teacherId: teacherId,
          image: _photo!,
        );
      }

      if (!mounted) return;

      await _showSuccessDialog(
        username: username,
        temporaryPassword: temporaryPassword,
      );
    } catch (error) {
      if (!mounted) return;

      debugPrint('Teacher registration error: $error');

      await _showErrorDialog('Unable to register teacher. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool requiredField = false,
    TextInputType? keyboardType,
    int maxLines = 1,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        inputFormatters: inputFormatters,
        cursorColor: AppColors.primary,
        style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 19, color: AppColors.authIcon),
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
        ),
        validator: (value) {
          final text = value?.trim() ?? '';

          if (requiredField && text.isEmpty) {
            return 'Please enter $label';
          }

          if (text.isNotEmpty &&
              label == 'Email' &&
              !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
            return 'Enter a valid email address';
          }

          if (text.isNotEmpty &&
              label == 'Mobile number' &&
              !RegExp(r'^\+?[0-9]{9,15}$').hasMatch(text)) {
            return 'Enter a valid mobile number';
          }

          return null;
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        title: const Text(
          'Register teacher',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile photo
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: AppColors.moduleIconBackground,
                            backgroundImage: _selectedImageBytes != null
                                ? MemoryImage(_selectedImageBytes!)
                                : null,
                            child: _selectedImageBytes == null
                                ? const Icon(
                                    Icons.person,
                                    size: 45,
                                    color: AppColors.authHeading,
                                  )
                                : null,
                          ),

                          Positioned(
                            bottom: 0,
                            right: -3,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: AppColors.primary,
                              child: const Icon(
                                Icons.camera_alt,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _photo == null
                          ? 'Profile photo (optional)'
                          : 'Photo selected — tap to change',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.authHeading,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              _field(
                controller: _nameController,
                label: 'Full name',
                icon: Icons.person_outline,
                requiredField: true,
              ),
              _field(
                controller: _nicController,
                label: 'NIC',
                icon: Icons.badge_outlined,
                requiredField: true,
              ),
              _field(
                controller: _mobileController,
                label: 'Mobile number',
                icon: Icons.phone_android_outlined,
                keyboardType: TextInputType.phone,
                requiredField: true,
              ),

              PrivacySettingTile(
                title: 'Publish mobile number',
                description: _publishMobile
                    ? 'Public — visible on the teacher profile'
                    : 'Private — teacher and authorized admins only',
                isPublic: _publishMobile,
                onChanged: (value) {
                  setState(() => _publishMobile = value);
                },
              ),

              const SizedBox(height: 12),

              _field(
                controller: _emailController,
                label: 'Email',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
              ),
              _field(
                controller: _qualificationsController,
                label: 'Qualifications',
                icon: Icons.workspace_premium_outlined,
                maxLines: 2,
              ),
              _field(
                controller: _aboutController,
                label: 'About (optional)',
                icon: Icons.info_outline,
                maxLines: 3,
              ),

              _sectionTitle('Address'),

              _field(
                controller: _addressController,
                label: 'Street address',
                icon: Icons.home_work_outlined,
                maxLines: 2,
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: DropdownButtonFormField<String>(
                  initialValue: _districtId,
                  decoration: InputDecoration(
                    labelText: 'District',
                    prefixIcon: const Icon(
                      Icons.map_outlined,
                      color: AppColors.authIcon,
                    ),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  //  value: _districtId,

                  items: _apiDistricts.map((district) {
                    return DropdownMenuItem<String>(
                      value: district.id,
                      child: Text(district.name),
                    );
                  }).toList(),

                  hint: Text(
                    _isLoadingDistricts
                        ? 'Loading districts...'
                        : 'Select district',
                  ),

                  onChanged: (value) async {
                    if (value == null) return;

                    setState(() {
                      _districtId = value;
                      _cityId = null;
                    });

                    await _loadCities(value);
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Select a district';
                    }
                    return null;
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: DropdownButtonFormField<String>(
                  initialValue: _cityId,
                  decoration: InputDecoration(
                    labelText: 'City / Town',
                    prefixIcon: const Icon(Icons.location_city_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _apiCities.map((city) {
                    return DropdownMenuItem<String>(
                      value: city.id,
                      child: Text(city.name),
                    );
                  }).toList(),

                  hint: Text(
                    _isLoadingCities
                        ? 'Loading cities...'
                        : 'Select city / town',
                  ),

                  onChanged: (value) {
                    setState(() {
                      _cityId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Select a city';
                    }
                    return null;
                  },
                ),
              ),
              _field(
                controller: _postalCodeController,
                label: 'ZIP / Postal code',
                icon: Icons.markunread_mailbox_outlined,
                keyboardType: TextInputType.text,
              ),

              PrivacySettingTile(
                title: 'Publish address',
                description: _publishAddress
                    ? 'Public — visible on the teacher profile'
                    : 'Private — teacher and authorized admins only',
                isPublic: _publishAddress,
                onChanged: (value) {
                  setState(() => _publishAddress = value);
                },
              ),

              _sectionTitle('Subjects'),

              const Text(
                'Select the subjects this teacher will teach '
                'at the current institute.',
                style: TextStyle(fontSize: 11, color: AppColors.authIcon),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: _addSubject,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add subject'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              if (_selectedSubjects.isEmpty)
                const Text(
                  'No subjects selected',
                  style: TextStyle(fontSize: 11, color: AppColors.authIcon),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _selectedSubjects.map((subject) {
                    return InputChip(
                      label: Text(
                        subject.name,
                        style: const TextStyle(fontSize: 11),
                      ),
                      onDeleted: () {
                        setState(() {
                          _selectedSubjects.remove(subject);
                        });
                      },
                      deleteIconColor: AppColors.primary,
                      backgroundColor: AppColors.moduleIconBackground,
                    );
                  }).toList(),
                ),

              const SizedBox(height: 22),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Send login details by SMS',
                  style: TextStyle(fontSize: 12, color: AppColors.authHeading),
                ),
                value: _sendLoginSms,
                activeThumbColor: AppColors.primary,
                onChanged: (value) {
                  setState(() => _sendLoginSms = value);
                },
              ),

              const SizedBox(height: 16),

              PrimaryButton(
                text: 'Register teacher',
                icon: Icons.person_add_alt_1,
                isLoading: _isSubmitting,
                onPressed: _registerTeacher,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
