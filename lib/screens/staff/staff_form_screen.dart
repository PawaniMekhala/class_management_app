import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../models/staff_model.dart';
import '../../providers/staff_provider.dart';
import '../../providers/selected_institute_provider.dart';
import '../../providers/staff_role_provider.dart';

class StaffFormScreen extends StatefulWidget {
  final StaffModel? staff;

  const StaffFormScreen({super.key, this.staff});

  @override
  State<StaffFormScreen> createState() => _StaffFormScreenState();
}

class _StaffFormScreenState extends State<StaffFormScreen> {
  bool _hasFormPermission() {
    final permissions = context.read<SelectedInstituteProvider>();

    return _isEditing
        ? permissions.canEditModule('Staff')
        : permissions.canCreateModule('Staff');
  }

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  late final TextEditingController _designationController;
  late final TextEditingController _nicController;

  String? _selectedRole;
  String? _selectedRoleId;

  bool get _isEditing => widget.staff != null;

  @override
  void initState() {
    super.initState();

    final staff = widget.staff;

    _nameController = TextEditingController(text: staff?.name ?? '');
    _mobileController = TextEditingController(text: staff?.mobile ?? '');
    _emailController = TextEditingController(text: staff?.email ?? '');
    _designationController = TextEditingController(
      text: staff?.designation ?? '',
    );
    _nicController = TextEditingController(text: staff?.nic ?? '');

    _selectedRole = staff?.role;
    _selectedRoleId = staff?.roleId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRoles();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _designationController.dispose();
    _nicController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: AppColors.authIcon),
      prefixIcon: Icon(icon, color: AppColors.authIcon, size: 19),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, bottom: 5),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 13, color: AppColors.authHeading),
          decoration: _inputDecoration(hint: hint, icon: icon),
          validator: validator,
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String? _mobileValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Mobile number is required';
    }

    if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
      return 'Enter a valid 10-digit mobile number';
    }

    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  Future<void> _loadRoles() async {
    if (!_hasFormPermission()) return;
    final instituteId = context
        .read<SelectedInstituteProvider>()
        .selectedInstituteId;

    final provider = context.read<StaffRoleProvider>();

    await provider.loadRoles(instituteId);

    if (!mounted) return;

    final existingRole = provider.roles.where(
      (role) => role.id == _selectedRoleId || role.name == _selectedRole,
    );

    if (existingRole.isNotEmpty) {
      setState(() {
        _selectedRole = existingRole.first.name;
        _selectedRoleId = existingRole.first.id;
      });
    }
  }

  Future<void> _showCreatedStaffCredentials(Map<String, dynamic> result) async {
    final username = result['username']?.toString() ?? '';
    final temporaryPassword = result['temporaryPassword']?.toString() ?? '';
    final isExistingAccount = result['isExistingAccount'] == true;
    final smsQueued = result['smsQueued'] == true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Staff registered successfully'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (username.isNotEmpty) ...[
                  const Text(
                    'Username',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 5),
                  SelectableText(username),
                  const SizedBox(height: 16),
                ],
                if (temporaryPassword.isNotEmpty) ...[
                  const Text(
                    'Temporary password',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 5),
                  SelectableText(temporaryPassword),
                  const SizedBox(height: 16),
                ],
                if (isExistingAccount)
                  const Text(
                    'This staff member is linked to an existing account. '
                    'The existing account credentials have not been changed.',
                  )
                else if (temporaryPassword.isEmpty)
                  const Text(
                    'The account was created, but no temporary password '
                    'was returned by the server.',
                  ),
                const SizedBox(height: 12),
                Text(
                  smsQueued
                      ? 'Credentials have been queued for SMS delivery.'
                      : 'Credentials were not queued for SMS delivery.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveStaff() async {
    if (!_hasFormPermission()) {
      await AppMessageDialog.show(
        context,
        title: 'Permission Denied',
        message: 'You do not have permission to save staff details.',
        type: AppMessageType.warning,
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    if (_selectedRoleId == null || _selectedRoleId!.isEmpty) {
      await AppMessageDialog.show(
        context,
        title: 'Role Required',
        message: 'Please select a role before saving staff details.',
        type: AppMessageType.warning,
      );
      return;
    }

    final provider = context.read<StaffProvider>();

    if (provider.isSaving) return;

    final name = _nameController.text.trim();
    final mobile = _mobileController.text.trim();
    final email = _emailController.text.trim();
    final designation = _designationController.text.trim();

    bool success = false;

    if (_isEditing) {
      final updatedStaff = widget.staff!.copyWith(
        name: name,
        mobile: mobile,
        email: email,
        role: _selectedRole!,
        roleId: _selectedRoleId!,
        designation: designation,
        nic: _nicController.text.trim(),
      );

      success = await provider.updateStaff(updatedStaff);
    } else {
      final instituteId = context
          .read<SelectedInstituteProvider>()
          .selectedInstituteId;

      final creationResult = await provider.createStaff(
        instituteId: instituteId,
        name: name,
        mobile: mobile,
        email: email,
        role: _selectedRole!,
        roleId: _selectedRoleId!,
        designation: designation,
      );

      if (creationResult != null) {
        success = true;

        if (mounted) {
          await _showCreatedStaffCredentials(creationResult);
        }
      }
    }

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      await AppMessageDialog.show(
        context,
        title: 'Error',
        message: provider.errorMessage ?? 'Unable to save staff.',
        type: AppMessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canAccessForm = _isEditing
        ? permissions.canEditModule('Staff')
        : permissions.canCreateModule('Staff');
    return Scaffold(
      backgroundColor: AppColors.authBackground,
      appBar: AppBar(
        backgroundColor: AppColors.authBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.authHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit staff' : 'Register staff',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: !canAccessForm
          ? const Center(
              child: Text('You do not have permission to access this form.'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTextField(
                      label: 'Full name',
                      hint: 'Enter full name',
                      icon: Icons.person_outline,
                      controller: _nameController,
                      validator: _requiredValidator,
                    ),
                    _buildTextField(
                      label: 'Mobile number',
                      hint: 'Enter mobile number',
                      icon: Icons.phone_android_outlined,
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      validator: _mobileValidator,
                    ),
                    _buildTextField(
                      label: 'Email',
                      hint: 'Enter email address',
                      icon: Icons.email_outlined,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: _emailValidator,
                    ),
                    if (_isEditing)
                      _buildTextField(
                        label: 'NIC (optional)',
                        hint: 'Enter NIC number',
                        icon: Icons.badge_outlined,
                        controller: _nicController,
                      ),
                    _buildLabel('Role'),
                    Consumer<StaffRoleProvider>(
                      builder: (context, roleProvider, child) {
                        final roles = roleProvider.roles;

                        final selectedValue =
                            roles.any((role) => role.id == _selectedRoleId)
                            ? _selectedRoleId
                            : null;

                        return DropdownButtonFormField<String>(
                          initialValue: selectedValue,
                          isExpanded: true,
                          decoration: _inputDecoration(
                            hint: 'Select role',
                            icon: Icons.admin_panel_settings_outlined,
                          ),
                          hint: const Text(
                            'Select role',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.authIcon,
                            ),
                          ),
                          items: roles.map((role) {
                            return DropdownMenuItem<String>(
                              value: role.id,
                              child: Text(
                                role.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.authHeading,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            final selected = roles.where(
                              (role) => role.id == value,
                            );

                            if (selected.isEmpty) return;

                            setState(() {
                              _selectedRoleId = selected.first.id;
                              _selectedRole = selected.first.name;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a role';
                            }
                            return null;
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(
                      label: 'Designation (optional)',
                      hint: 'Designation (optional)',
                      icon: Icons.work_outline,
                      controller: _designationController,
                    ),
                    const SizedBox(height: 4),
                    Consumer<StaffProvider>(
                      builder: (context, provider, child) {
                        return SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: provider.isSaving ? null : _saveStaff,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              elevation: 0,
                            ),
                            child: provider.isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Save',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
