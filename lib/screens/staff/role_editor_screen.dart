import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/constants/permission_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/staff_role_model.dart';
import '../../providers/staff_role_provider.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class RoleEditorScreen extends StatefulWidget {
  final StaffRoleModel role;

  const RoleEditorScreen({super.key, required this.role});

  @override
  State<RoleEditorScreen> createState() => _RoleEditorScreenState();
}

class _RoleEditorScreenState extends State<RoleEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  late Map<String, Map<String, bool>> _permissions;

  bool _hasChanges = false;

  bool get _isEditable => !widget.role.isProtected;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.role.name);

    _descriptionController = TextEditingController(
      text: widget.role.description,
    );

    _permissions = PermissionConstants.copyPermissions(widget.role.permissions);

    _nameController.addListener(_checkChanges);
    _descriptionController.addListener(_checkChanges);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _checkChanges() {
    if (!_isEditable ||
        !context.read<SelectedInstituteProvider>().canEditModule('Roles')) {
      return;
    }

    final nameChanged = _nameController.text.trim() != widget.role.name;

    final descriptionChanged =
        _descriptionController.text.trim() != widget.role.description;

    bool permissionsChanged = false;

    for (final module in PermissionConstants.modules) {
      for (final action in PermissionConstants.actions) {
        if (_permissions[module]?[action] !=
            (widget.role.permissions[module]?[action] ?? false)) {
          permissionsChanged = true;
          break;
        }
      }

      if (permissionsChanged) break;
    }

    if (mounted) {
      setState(() {
        _hasChanges = nameChanged || descriptionChanged || permissionsChanged;
      });
    }
  }

  void _togglePermission(String module, String action, bool value) {
    if (!_isEditable ||
        !context.read<SelectedInstituteProvider>().canEditModule('Roles')) {
      return;
    }

    setState(() {
      _permissions[module]![action] = value;
    });

    _checkChanges();
  }

  Future<void> _saveRole() async {
    final permissions = context.read<SelectedInstituteProvider>();

    if (!_isEditable || !permissions.canEditModule('Roles')) return;

    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<StaffRoleProvider>();

    if (provider.isSaving) return;

    final updatedRole = widget.role.copyWith(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      permissions: PermissionConstants.copyPermissions(_permissions),
    );

    try {
      final success = await provider.updateRole(updatedRole);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, 'updated');
      } else {
        await AppMessageDialog.show(
          context,
          title: 'Update failed',
          message: provider.errorMessage ?? 'Unable to save role.',
          type: AppMessageType.error,
        );

        if (!mounted) return;

        Navigator.pop(context, 'failed');
      }
    } catch (error) {
      if (!mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Update failed',
        message: error.toString(),
        type: AppMessageType.error,
      );

      if (!mounted) return;

      Navigator.pop(context, 'failed');
    }
  }

  Future<bool> _confirmDiscardChanges() async {
    if (!_hasChanges) return true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text(
            'You have unsaved permission changes. '
            'Are you sure you want to leave?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Continue editing'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    return discard ?? false;
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 5),
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
            ),
          ),

          TextFormField(
            controller: controller,
            readOnly:
                !_isEditable ||
                !context.read<SelectedInstituteProvider>().canEditModule(
                  'Roles',
                ),
            style: const TextStyle(fontSize: 12, color: AppColors.authHeading),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 13,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            validator: isRequired
                ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Role name is required';
                    }
                    return null;
                  }
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionTable() {
    const moduleWidth = 130.0;
    const actionWidth = 64.0;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 45,
        dataRowMinHeight: 42,
        dataRowMaxHeight: 42,
        horizontalMargin: 8,
        columnSpacing: 0,
        headingTextStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.authHeading,
        ),
        dataTextStyle: const TextStyle(
          fontSize: 11,
          color: AppColors.authHeading,
        ),
        columns: [
          DataColumn(
            label: SizedBox(width: moduleWidth, child: const Text('Module')),
          ),

          ...PermissionConstants.actions.map(
            (action) => DataColumn(
              label: SizedBox(
                width: actionWidth,
                child: Text(action, textAlign: TextAlign.center),
              ),
            ),
          ),
        ],
        rows: PermissionConstants.modules.map((module) {
          return DataRow(
            cells: [
              DataCell(
                SizedBox(
                  width: moduleWidth,
                  child: Text(
                    module,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),

              ...PermissionConstants.actions.map((action) {
                final checked = _permissions[module]?[action] ?? false;

                return DataCell(
                  SizedBox(
                    width: actionWidth,
                    child: Center(
                      child: Checkbox(
                        value: checked,
                        activeColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.authIcon,
                          width: 1.4,
                        ),
                        onChanged:
                            _isEditable &&
                                context
                                    .read<SelectedInstituteProvider>()
                                    .canEditModule('Roles')
                            ? (value) {
                                _togglePermission(
                                  module,
                                  action,
                                  value ?? false,
                                );
                              }
                            : null,
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        }).toList(),
      ),
    );
  }

  Future<void> _deleteRole() async {
    final permissions = context.read<SelectedInstituteProvider>();

    if (widget.role.isProtected || !permissions.canDeleteModule('Roles')) {
      return;
    }

    final staffProvider = context.read<StaffProvider>();
    final roleProvider = context.read<StaffRoleProvider>();

    final assignedStaff = staffProvider.allStaff.where((staff) {
      return staff.instituteId == widget.role.instituteId &&
          staff.role.trim().toLowerCase() ==
              widget.role.name.trim().toLowerCase();
    }).toList();

    if (assignedStaff.isNotEmpty) {
      await AppMessageDialog.show(
        context,
        title: 'Cannot delete role',
        message:
            '${assignedStaff.length} staff member(s) are assigned to '
            '${widget.role.name}. Reassign them before deleting this role.',
        type: AppMessageType.error,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete role?'),
          content: Text(
            'Are you sure you want to delete '
            '"${widget.role.name}"?\n\n'
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    final success = await roleProvider.deleteRole(
      instituteId: widget.role.instituteId,
      roleId: widget.role.id,
      hasAssignedStaff: assignedStaff.isNotEmpty,
    );

    if (!mounted) return;

    if (success) {
      setState(() {
        _hasChanges = false;
      });

      Navigator.of(context).pop('deleted');
    } else {
      await AppMessageDialog.show(
        context,
        title: 'Deletion failed',
        message: roleProvider.errorMessage ?? 'Unable to delete role.',
        type: AppMessageType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewRoles = permissions.canViewModule('Roles');
    final canEditRoles = permissions.canEditModule('Roles');
    final canDeleteRoles = permissions.canDeleteModule('Roles');

    final canModifyRole = _isEditable && canEditRoles;
    return PopScope(
      canPop: !canModifyRole || !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldDiscard = await _confirmDiscardChanges();

        if (!shouldDiscard) return;

        if (!mounted) return;

        setState(() {
          _hasChanges = false;
        });

        Navigator.of(this.context).pop('discarded');
      },
      child: Scaffold(
        backgroundColor: AppColors.authBackground,

        appBar: AppBar(
          backgroundColor: AppColors.authBackground,
          foregroundColor: AppColors.authHeading,
          elevation: 0,
          title: Text(
            widget.role.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          actions: [
            if (canViewRoles && _isEditable && canDeleteRoles)
              Consumer<StaffRoleProvider>(
                builder: (context, provider, child) {
                  return IconButton(
                    tooltip: 'Delete role',
                    onPressed: provider.isSaving ? null : _deleteRole,
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                  );
                },
              ),
          ],
        ),

        body: !canViewRoles
            ? const Center(
                child: Text('You do not have permission to view roles.'),
              )
            : Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTextField(
                              label: 'Role name',
                              controller: _nameController,
                              isRequired: true,
                            ),

                            _buildTextField(
                              label: 'Description (optional)',
                              controller: _descriptionController,
                            ),

                            const SizedBox(height: 10),

                            const Text(
                              'Permissions',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.authHeading,
                              ),
                            ),

                            const SizedBox(height: 12),

                            if (!_isEditable)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  'This role has full access and its permissions cannot be modified.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.authIcon,
                                  ),
                                ),
                              ),

                            _buildPermissionTable(),
                          ],
                        ),
                      ),
                    ),

                    if (canModifyRole)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Consumer<StaffRoleProvider>(
                          builder: (context, provider, child) {
                            return SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: provider.isSaving || !_hasChanges
                                    ? null
                                    : _saveRole,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: provider.isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Save',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
