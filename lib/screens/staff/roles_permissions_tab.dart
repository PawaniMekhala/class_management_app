import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/staff_role_model.dart';
import '../../providers/selected_institute_provider.dart';
import '../../providers/staff_provider.dart';
import '../../providers/staff_role_provider.dart';
import '../../widgets/cards/staff_role_card.dart';
import '../../widgets/buttons/register_fab.dart';
import 'role_editor_screen.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

import 'new_role_screen.dart';

class RolesPermissionsTab extends StatefulWidget {
  const RolesPermissionsTab({super.key});

  @override
  State<RolesPermissionsTab> createState() => _RolesPermissionsTabState();
}

class _RolesPermissionsTabState extends State<RolesPermissionsTab> {
  final TextEditingController _searchController = TextEditingController();

  int? _loadedInstituteId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final permissions = context.watch<SelectedInstituteProvider>();

    if (!permissions.canViewModule('Roles')) return;

    final instituteId = permissions.selectedInstituteId;

    if (_loadedInstituteId == instituteId) return;

    _loadedInstituteId = instituteId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _searchController.clear();

      final provider = context.read<StaffRoleProvider>();
      provider.clearSearch();
      provider.loadRoles(instituteId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _getStaffCount(StaffRoleModel role) {
    final staffProvider = context.read<StaffProvider>();

    return staffProvider.allStaff.where((member) {
      return member.instituteId == role.instituteId &&
          member.role.trim().toLowerCase() == role.name.trim().toLowerCase();
    }).length;
  }

  Future<void> _openNewRoleScreen() async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule('Roles')) {
      return;
    }
    final roleProvider = context.read<StaffRoleProvider>();

    final instituteProvider = context.read<SelectedInstituteProvider>();

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<StaffRoleProvider>.value(
              value: roleProvider,
            ),
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: instituteProvider,
            ),
          ],
          child: const NewRoleScreen(),
        ),
      ),
    );

    if (!mounted) return;

    if (saved == true) {
      _searchController.clear();
      roleProvider.clearSearch();

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Role created successfully.',
        type: AppMessageType.success,
      );
    }
  }

  Future<void> _openRoleDetails(StaffRoleModel role) async {
    if (!context.read<SelectedInstituteProvider>().canViewModule('Roles')) {
      return;
    }

    final roleProvider = context.read<StaffRoleProvider>();
    final staffProvider = context.read<StaffProvider>();
    final instituteProvider = context.read<SelectedInstituteProvider>();

    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider<StaffRoleProvider>.value(
              value: roleProvider,
            ),
            ChangeNotifierProvider<StaffProvider>.value(value: staffProvider),
            ChangeNotifierProvider<SelectedInstituteProvider>.value(
              value: instituteProvider,
            ),
          ],
          child: RoleEditorScreen(role: role),
        ),
      ),
    );

    if (!mounted) return;

    if (result == 'updated') {
      await AppMessageDialog.show(
        context,
        title: 'Role updated',
        message: 'Role details and permissions were updated successfully.',
        type: AppMessageType.success,
      );
    } else if (result == 'failed') {
      roleProvider.clearError();
    } else if (result == 'deleted') {
      await AppMessageDialog.show(
        context,
        title: 'Role deleted',
        message: 'The role was deleted successfully.',
        type: AppMessageType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();

    final canViewRoles = permissions.canViewModule('Roles');
    final canCreateRoles = permissions.canCreateModule('Roles');

    if (!canViewRoles) {
      return const Center(
        child: Text('You do not have permission to view roles.'),
      );
    }

    return Column(
      children: [
        // Search roles.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              context.read<StaffRoleProvider>().searchRoles(value);
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Search roles',
              hintStyle: const TextStyle(
                fontSize: 12,
                color: AppColors.authIcon,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.authIcon,
                size: 20,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context.read<StaffRoleProvider>().clearSearch();
                        setState(() {});
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),

        // Role list.
        Expanded(
          child: Consumer2<StaffRoleProvider, StaffProvider>(
            builder: (context, roleProvider, staffProvider, child) {
              if (roleProvider.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (roleProvider.errorMessage != null) {
                return Center(child: Text(roleProvider.errorMessage!));
              }

              final roles = roleProvider.roles;

              if (roles.isEmpty) {
                return const Center(
                  child: Text(
                    'No roles found.',
                    style: TextStyle(color: AppColors.authIcon),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: roles.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final role = roles[index];

                  return StaffRoleCard(
                    role: role,
                    staffCount: _getStaffCount(role),
                    onTap: () => _openRoleDetails(role),
                  );
                },
              );
            },
          ),
        ),

        // New role button.
        if (canCreateRoles)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: RegisterFab(
                label: 'New role',
                onPressed: _openNewRoleScreen,
              ),
            ),
          ),
      ],
    );
  }
}
