import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';

import '../../models/teacher_detail_model.dart';
import '../../providers/teacher_update_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/common/privacy_setting_tile.dart';
import '../../core/services/location_service.dart';
import '../../models/district_model.dart';
import '../../models/city_model.dart';
import '../../models/master_subject_model.dart';
import '../../providers/master_subject_provider.dart';

class EditTeacherScreen extends StatefulWidget {
  final TeacherDetailModel teacher;

  const EditTeacherScreen({super.key, required this.teacher});

  @override
  State<EditTeacherScreen> createState() => _EditTeacherScreenState();
}

class _EditTeacherScreenState extends State<EditTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  // final _service = TeacherRegistrationService();
  final _imagePicker = ImagePicker();

  final _nameController = TextEditingController();
  final _nicController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _qualificationsController = TextEditingController();
  final _aboutController = TextEditingController();
  final _addressController = TextEditingController();
  // final _cityController = TextEditingController();
  final _postalCodeController = TextEditingController();

  final _locationService = LocationService();

  List<DistrictModel> _apiDistricts = [];
  List<CityModel> _apiCities = [];

  String? _districtId;
  String? _district;
  String? _cityId;
  String? _city;

  bool _isLoadingDistricts = false;
  bool _isLoadingCities = false;

  int _cityRequestVersion = 0;
  final List<MasterSubjectModel> _selectedSubjects = [];

  XFile? _photo;

  bool _publishMobile = false;
  bool _publishAddress = false;
  bool _isSubmitting = false;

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

  @override
  void initState() {
    super.initState();

    _districtId = widget.teacher.districtId;
    _cityId = widget.teacher.cityId;

    _loadDistricts();

    // if (_districtId != null && _districtId!.isNotEmpty) {
    if ((_districtId ?? '').isNotEmpty) {
      _loadCities(_districtId!, preserveSelection: true);
    }

    _nameController.text = widget.teacher.name;

    _nicController.text = widget.teacher.nic ?? '';

    _mobileController.text = widget.teacher.mobile ?? '';

    _emailController.text = widget.teacher.email ?? '';

    _qualificationsController.text = widget.teacher.qualifications ?? '';

    _aboutController.text = widget.teacher.about ?? '';

    _addressController.text = widget.teacher.address ?? '';

    _postalCodeController.text = widget.teacher.postalCode;

    _publishMobile = widget.teacher.publishMobile;

    _publishAddress = widget.teacher.publishAddress;

    _selectedSubjects.addAll(widget.teacher.subjects);

    //   _cityController.text =
    //     widget.teacher.city ?? '';

    // _district = widget.teacher.district;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MasterSubjectProvider>().loadSubjects();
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
    // _cityController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 75,
        maxWidth: 1000,
      );

      if (photo != null && mounted) {
        setState(() => _photo = photo);
      }
    } catch (_) {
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

  Future<void> _updateTeacher() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    if (_selectedSubjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one subject.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final body = {
        "teacherId": widget.teacher.teacherId,

        "fullName": _nameController.text.trim(),

        "nic": _nicController.text.trim(),

        "mobile": _mobileController.text.trim(),

        "email": _emailController.text.trim(),

        "qualifications": _qualificationsController.text.trim(),

        "bio": _aboutController.text.trim(),

        "address": _addressController.text.trim(),

        "postalCode": _postalCodeController.text.trim(),

        "districtId": _districtId,

        "cityId": _cityId,

        "publishMobile": _publishMobile,

        "publishAddress": _publishAddress,

        // Subject IDs must be supplied here.
        "masterSubjectIds": _selectedSubjects.map((e) => e.id).toList(),
      };

      final provider = context.read<TeacherUpdateProvider>();

      final success = await provider.updateTeacher(body);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Teacher updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to update teacher.')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong while updating.')),
      );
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
          'Edit teacher',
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
                            radius: 42,
                            backgroundColor: AppColors.moduleIconBackground,
                            child: _photo == null
                                ? const Text(
                                    '?',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.authHeading,
                                    ),
                                  )
                                : const Icon(
                                    Icons.check,
                                    color: AppColors.primary,
                                    size: 32,
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: -3,
                            child: CircleAvatar(
                              radius: 13,
                              backgroundColor: AppColors.primary,
                              child: const Icon(
                                Icons.camera_alt,
                                size: 14,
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
                  items: _apiDistricts.map((district) {
                    return DropdownMenuItem<String>(
                      value: district.id,
                      child: Text(district.name),
                    );
                  }).toList(),
                  onChanged: (value) async {
                    if (value == null) return;

                    setState(() {
                      _districtId = value;
                      _cityId = null;
                    });

                    await _loadCities(value);
                  },
                  validator: (value) =>
                      value == null ? 'Select a district' : null,
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: DropdownButtonFormField<String>(
                  value: _cityId,
                  decoration: InputDecoration(
                    labelText: 'City / Town',
                    prefixIcon: const Icon(Icons.location_city_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _apiCities.map((city) {
                    return DropdownMenuItem(
                      value: city.id,
                      child: Text(city.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _cityId = value;
                    });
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

              const SizedBox(height: 16),

              PrimaryButton(
                text: 'Update teacher',
                // icon: Icons.person_add_alt_1,
                icon: Icons.save,
                isLoading: _isSubmitting,
                onPressed: _updateTeacher,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
