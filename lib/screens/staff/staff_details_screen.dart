import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../widgets/dialogs/app_message_dialog.dart';
import '../../core/theme/app_colors.dart';
import '../../models/staff_model.dart';
import '../../providers/staff_provider.dart';
import '../../providers/selected_institute_provider.dart';
import '../../providers/staff_role_provider.dart';
import 'staff_form_screen.dart';

class StaffDetailsScreen extends StatefulWidget {
  final StaffModel staff;

  const StaffDetailsScreen({super.key, required this.staff});

  @override
  State<StaffDetailsScreen> createState() => _StaffDetailsScreenState();
}

class _StaffDetailsScreenState extends State<StaffDetailsScreen> {
  late StaffModel _staff;
  bool _isLoadingDetails = true;
  String? _detailsError;
  bool _isChangingStatus = false;
  bool _isResettingPassword = false;

  @override
  void initState() {
    super.initState();
    _staff = widget.staff;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadStaffDetails();
    });
  }

  Future<void> _loadStaffDetails() async {
    final provider = context.read<StaffProvider>();
    final instituteId = context
        .read<SelectedInstituteProvider>()
        .selectedInstituteId;

    final result = await provider.getStaffById(
      staffId: _staff.apiId,
      instituteId: instituteId,
    );

    if (!mounted) return;

    setState(() {
      if (result != null) {
        _staff = result;
        _detailsError = null;
      } else {
        _detailsError =
            provider.errorMessage ?? 'Unable to load the latest staff details.';
      }

      _isLoadingDetails = false;
    });
  }

  Future<void> _editStaff() async {
    final staffProvider = context.read<StaffProvider>();
    final instituteProvider = context.read<SelectedInstituteProvider>();

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<StaffProvider>.value(value: staffProvider),
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: instituteProvider,
            ),
            ChangeNotifierProvider<StaffRoleProvider>(
              create: (_) => StaffRoleProvider(),
            ),
          ],
          child: StaffFormScreen(staff: _staff),
        ),
      ),
    );

    if (!mounted || saved != true) return;

    await staffProvider.loadStaff(instituteProvider.selectedInstituteId);

    final updatedStaff = staffProvider.allStaff.where(
      (item) => item.apiId == _staff.apiId,
    );

    if (updatedStaff.isNotEmpty && mounted) {
      setState(() {
        _staff = updatedStaff.first;
      });
    }

    if (mounted) {
      // ScaffoldMessenger.of(context).showSnackBar(
      // const SnackBar(
      //   content: Text('Staff details updated successfully.'),
      //   backgroundColor: Colors.green,
      // ),
      // );
      AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Staff details updated successfully.',
        type: AppMessageType.success,
      );
    }
  }

  Future<void> _manageStatus() async {
    final newStatus = _staff.isActive ? 'Disabled' : 'Active';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$newStatus Staff Member?'),
        content: Text('Are you sure you want to $newStatus ${_staff.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(newStatus),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isChangingStatus = true);

    final instituteId = context
        .read<SelectedInstituteProvider>()
        .selectedInstituteId;
    final provider = context.read<StaffProvider>();

    final success = await provider.setStaffStatus(
      staffId: _staff.apiId,
      status: newStatus,
      instituteId: instituteId,
    );

    if (!mounted) return;

    setState(() {
      _isChangingStatus = false;

      if (success) {
        _staff = _staff.copyWith(status: newStatus);
      }
    });

    await AppMessageDialog.show(
      context,
      title: success ? 'Success' : 'Error',
      message: success
          ? '${_staff.name} has been $newStatus successfully.'
          : provider.errorMessage ?? 'Unable to update staff status.',
      type: success ? AppMessageType.success : AppMessageType.error,
    );

    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(
    //     content: Text(
    //       success
    //           ? '${_staff.name} has been $newStatus successfully.'
    //           : provider.errorMessage ?? 'Unable to update staff status.',
    //     ),
    //     backgroundColor: success ? Colors.green : Colors.red,
    //   ),
    // );
  }

  Future<void> _resetPassword() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Staff Password?'),
        content: Text(
          'Are you sure you want to reset the password for ${_staff.name}? '
          'A new temporary password will be generated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reset Password'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isResettingPassword = true);

    final provider = context.read<StaffProvider>();
    final result = await provider.resetStaffPassword(staffId: _staff.apiId);

    if (!mounted) return;

    setState(() => _isResettingPassword = false);

    if (result == null) {
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text(
      //       provider.errorMessage ?? 'Unable to reset staff password.',
      //     ),
      //     backgroundColor: Colors.red,
      //   ),
      // );
      await AppMessageDialog.show(
        context,
        title: 'Password Reset Failed',
        message: provider.errorMessage ?? 'Unable to reset staff password.',
        type: AppMessageType.error,
      );
      return;
    }

    final username = result['username']?.toString() ?? '';
    final temporaryPassword = result['temporaryPassword']?.toString() ?? '';
    final smsQueued = result['smsQueued'] == true;
    final isExistingAccount = result['isExistingAccount'] == true;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Password Reset Successful'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'The temporary login credentials have been generated.',
              ),
              const SizedBox(height: 16),
              const Text(
                'Username',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              SelectableText(username),
              const SizedBox(height: 12),
              const Text(
                'Temporary Password',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              SelectableText(
                temporaryPassword.isEmpty
                    ? 'Not returned by server'
                    : temporaryPassword,
              ),
              const SizedBox(height: 12),
              Text(
                'SMS status: ${smsQueued ? 'Credentials queued for SMS' : 'SMS not queued'}',
                style: TextStyle(
                  color: smsQueued ? Colors.green : Colors.orange,
                  fontSize: 13,
                ),
              ),
              if (isExistingAccount) ...[
                const SizedBox(height: 8),
                const Text(
                  'This staff member uses an existing account.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Please share the temporary password securely.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          if (username.isNotEmpty && temporaryPassword.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                Clipboard.setData(
                  ClipboardData(
                    text:
                        'Username: $username\n'
                        'Temporary Password: $temporaryPassword',
                  ),
                );
                // ScaffoldMessenger.of(context).showSnackBar(
                //   const SnackBar(content: Text('Credentials copied.')),
                // );
                if (!mounted) return;

                await AppMessageDialog.show(
                  context,
                  title: 'Copied',
                  message: 'Credentials copied successfully.',
                  type: AppMessageType.success,
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy credentials'),
            ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: AppColors.authIcon),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.authHeading,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _staff.isActive ? Colors.green : Colors.red;

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        title: const Text(
          'Staff Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
      ),
      body: _isLoadingDetails
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (_detailsError != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Could not refresh staff details. Showing previously loaded information.\n$_detailsError',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.deepOrange,
                        ),
                      ),
                    ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        // CircleAvatar(
                        //   radius: 32,
                        //   backgroundColor: AppColors.primary.withValues(
                        //     alpha: 0.10,
                        //   ),
                        //   child: Text(
                        //     _staff.name.isNotEmpty
                        //         ? _staff.name[0].toUpperCase()
                        //         : '?',
                        //     style: const TextStyle(
                        //       fontSize: 24,
                        //       fontWeight: FontWeight.w600,
                        //       color: AppColors.primary,
                        //     ),
                        //   ),
                        // ),
                        const SizedBox(height: 12),
                        Text(
                          _staff.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.authHeading,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _staff.role,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.authIcon,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _staff.status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.authHeading,
                          ),
                        ),
                        const Divider(height: 20),
                        _detailRow('Full Name', _staff.name),
                        _detailRow('Staff Code', _staff.staffCode),
                        _detailRow('Username', _staff.username),
                        _detailRow('Email', _staff.email ?? ''),
                        _detailRow('Mobile', _staff.mobile),
                        _detailRow('NIC', _staff.nic ?? ''),
                        _detailRow('Designation', _staff.designation ?? ''),
                        _detailRow('Role', _staff.role),
                        _detailRow('Joined Date', _staff.joinedDate),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _editStaff,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Staff'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isChangingStatus ? null : _manageStatus,
                      icon: _isChangingStatus
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.toggle_on_outlined),
                      label: Text(
                        _isChangingStatus
                            ? 'Updating...'
                            : _staff.isActive
                            ? 'Disable Staff'
                            : 'Activate Staff',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _staff.isActive
                            ? Colors.red
                            : Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isResettingPassword ? null : _resetPassword,
                      icon: _isResettingPassword
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.lock_reset),
                      label: Text(
                        _isResettingPassword
                            ? 'Resetting Password...'
                            : 'Reset Password',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
