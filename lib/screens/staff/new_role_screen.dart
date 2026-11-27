// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// import '../../core/theme/app_colors.dart';
// import '../../providers/selected_institute_provider.dart';
// import '../../providers/staff_role_provider.dart';

// class NewRoleScreen extends StatefulWidget {
//   const NewRoleScreen({super.key});

//   @override
//   State<NewRoleScreen> createState() => _NewRoleScreenState();
// }

// class _NewRoleScreenState extends State<NewRoleScreen> {
//   final _formKey = GlobalKey<FormState>();

//   final _nameController = TextEditingController();
//   final _descriptionController = TextEditingController();

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _descriptionController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveRole() async {
//     if (!_formKey.currentState!.validate()) return;

//     final instituteId = context
//         .read<SelectedInstituteProvider>()
//         .selectedInstituteId;

//     final provider = context.read<StaffRoleProvider>();

//     if (provider.isSaving) return;

//     final success = await provider.createRole(
//       instituteId: instituteId,
//       name: _nameController.text.trim(),
//       description: _descriptionController.text.trim(),
//     );

//     if (!mounted) return;

//     if (success) {
//       Navigator.pop(context, true);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(provider.errorMessage ?? 'Unable to create role.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.profileBackground,
//       appBar: AppBar(
//         backgroundColor: AppColors.profileBackground,
//         foregroundColor: AppColors.authHeading,
//         elevation: 0,
//         title: const Text(
//           'New role',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//             color: AppColors.authHeading,
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               const Text(
//                 'Role name',
//                 style: TextStyle(fontSize: 12, color: AppColors.authIcon),
//               ),

//               const SizedBox(height: 6),

//               TextFormField(
//                 controller: _nameController,
//                 decoration: InputDecoration(
//                   hintText: 'Enter role name',
//                   prefixIcon: const Icon(
//                     Icons.badge_outlined,
//                     color: AppColors.authIcon,
//                   ),
//                   filled: true,
//                   fillColor: AppColors.surface,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.trim().isEmpty) {
//                     return 'Please enter a role name';
//                   }
//                   return null;
//                 },
//               ),

//               const SizedBox(height: 16),

//               const Text(
//                 'Description (optional)',
//                 style: TextStyle(fontSize: 12, color: AppColors.authIcon),
//               ),

//               const SizedBox(height: 6),

//               TextFormField(
//                 controller: _descriptionController,
//                 maxLines: 3,
//                 decoration: InputDecoration(
//                   hintText: 'Describe this role',
//                   filled: true,
//                   fillColor: AppColors.surface,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(10),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 20),

//               Consumer<StaffRoleProvider>(
//                 builder: (context, provider, child) {
//                   return SizedBox(
//                     height: 44,
//                     child: ElevatedButton(
//                       onPressed: provider.isSaving ? null : _saveRole,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.primary,
//                         foregroundColor: Colors.white,
//                         elevation: 0,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                       ),
//                       child: provider.isSaving
//                           ? const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : const Text(
//                               'Save',
//                               style: TextStyle(fontWeight: FontWeight.w600),
//                             ),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/permission_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/selected_institute_provider.dart';
import '../../providers/staff_role_provider.dart';

class NewRoleScreen extends StatefulWidget {
  const NewRoleScreen({super.key});

  @override
  State<NewRoleScreen> createState() => _NewRoleScreenState();
}

class _NewRoleScreenState extends State<NewRoleScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  late Map<String, Map<String, bool>> _permissions;

  @override
  void initState() {
    super.initState();
    _permissions = PermissionConstants.emptyPermissions();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _togglePermission(String module, String action, bool value) {
    setState(() {
      _permissions[module]![action] = value;
    });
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
                        onChanged: (value) {
                          _togglePermission(module, action, value ?? false);
                        },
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

  Future<void> _saveRole() async {
    if (!_formKey.currentState!.validate()) return;

    final instituteId = context
        .read<SelectedInstituteProvider>()
        .selectedInstituteId;

    final provider = context.read<StaffRoleProvider>();

    if (provider.isSaving) return;

    final success = await provider.createRole(
      instituteId: instituteId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      permissions: _permissions,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Unable to create role.'),
          backgroundColor: Colors.red,
        ),
      );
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
          'New role',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.authHeading,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Role name',
                style: TextStyle(fontSize: 12, color: AppColors.authIcon),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Enter role name',
                  prefixIcon: const Icon(
                    Icons.badge_outlined,
                    color: AppColors.authIcon,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a role name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'Description (optional)',
                style: TextStyle(fontSize: 12, color: AppColors.authIcon),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Describe this role',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Permissions',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.authHeading,
                ),
              ),
              const SizedBox(height: 12),
              _buildPermissionTable(),
              const SizedBox(height: 20),
              Consumer<StaffRoleProvider>(
                builder: (context, provider, child) {
                  return SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: provider.isSaving ? null : _saveRole,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: provider.isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save',
                              style: TextStyle(fontWeight: FontWeight.w600),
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
