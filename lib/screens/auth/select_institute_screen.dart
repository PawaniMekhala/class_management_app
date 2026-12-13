import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/selected_institute_provider.dart';
import '../../core/navigation/role_dashboard_router.dart';
import '../../models/institute_model.dart';
import '../../widgets/cards/institute_card.dart';
import '../../providers/profile_provider.dart';
import '../../core/services/select_institute_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/navigation/logout_handler.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class SelectInstituteScreen extends StatefulWidget {
  final String userName;

  const SelectInstituteScreen({super.key, required this.userName});

  @override
  State<SelectInstituteScreen> createState() => _SelectInstituteScreenState();
}

class _SelectInstituteScreenState extends State<SelectInstituteScreen> {
  final SelectInstituteService _service = SelectInstituteService();
  bool _isSelectingInstitute = false;

  List<InstituteModel> institutes = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInstitutes();
  }

  Future<void> _loadInstitutes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _service.getMyInstitutes();

      if (!mounted) return;

      setState(() {
        institutes = result;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _selectInstitute(InstituteModel institute) async {
    if (_isSelectingInstitute) return;

    final instituteId = institute.apiInstituteId;
    final accessType = institute.accessType;

    if (instituteId == null ||
        instituteId.isEmpty ||
        accessType == null ||
        accessType.isEmpty) {
      await AppMessageDialog.show(
        context,
        title: 'Incomplete Information',
        message: 'Institute information is incomplete.',
        type: AppMessageType.error,
      );
      return;
    }

    setState(() {
      _isSelectingInstitute = true;
    });

    try {
      debugPrint('========== SELECT INSTITUTE START ==========');
      debugPrint('Selected Institute: ${institute.name}');
      debugPrint('Institute ID: $instituteId');
      debugPrint('Access Type: $accessType');

      final result = await _service.selectInstitute(
        instituteId: instituteId,
        accessType: accessType,
      );

      debugPrint('========== SELECT INSTITUTE SUCCESS ==========');
      debugPrint('Institute: ${institute.name}');
      debugPrint('New access token received: ${result.accessToken.isNotEmpty}');
      debugPrint(
        'New refresh token received: ${result.refreshToken.isNotEmpty}',
      );
      debugPrint('Must change password: ${result.mustChangePassword}');
      debugPrint('==============================================');

      if (!mounted) return;

      if (result.mustChangePassword) {
        await AppMessageDialog.show(
          context,
          title: 'Password Change Required',
          message: 'You must change your password before continuing.',
          type: AppMessageType.info,
        );
        return;
      }

      // Create providers for the selected institute.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MultiProvider(
            providers: [
              ChangeNotifierProvider(
                create: (_) {
                  final provider = SelectedInstituteProvider(
                    institutes: institutes,
                    selectedInstitute: institute,
                  );

                  // Store permissions returned by Select Institute API.
                  provider.setPermissions(result.permissions);

                  debugPrint('========== OWNER PERMISSIONS ==========');
                  debugPrint('Role: ${institute.role}');
                  debugPrint('Access Type: ${institute.accessType}');
                  debugPrint('Role Code: ${institute.roleCode}');

                  for (final permission in result.permissions) {
                    debugPrint(
                      'Module: ${permission.module} | '
                      'View: ${permission.canView} | '
                      'Create: ${permission.canCreate} | '
                      'Edit: ${permission.canEdit} | '
                      'Delete: ${permission.canDelete}',
                    );
                  }

                  debugPrint('=======================================');

                  debugPrint(
                    'Module permissions loaded: ${result.permissions.length}',
                  );

                  return provider;
                },
              ),
              ChangeNotifierProvider(
                create: (_) => DashboardProvider()..loadDashboard(institute.id),
              ),
              ChangeNotifierProvider(
                create: (_) =>
                    NotificationProvider()..loadNotifications(institute.id),
              ),
              ChangeNotifierProvider(
                create: (_) => ProfileProvider()..loadProfile(),
              ),
            ],
            child: RoleDashboardRouter.getDashboard(
              institute: institute,
              userName: widget.userName,
            ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      final message = error.toString().replaceFirst('Exception: ', '');

      await AppMessageDialog.show(
        context,
        title: 'Unable to Continue',
        message: message,
        type: AppMessageType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSelectingInstitute = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FC),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F5FC),
        elevation: 0,
        automaticallyImplyLeading: false,

        title: const Text(
          'Select institute',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF293B78),
          ),
        ),

        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined, color: Color(0xFF293B78)),
            onPressed: () {
              LogoutHandler.confirmAndLogout(context);
            },
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logged-in user's name
              Text(
                'Hi ${widget.userName}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF293B78),
                ),
              ),

              const SizedBox(height: 2),

              const Text(
                'Choose where to continue',
                style: TextStyle(fontSize: 12, color: Color(0xFF536184)),
              ),

              const SizedBox(height: 16),

              // Institute list
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_errorMessage!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _loadInstitutes,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : institutes.isEmpty
                    ? const Center(child: Text('No institutes available.'))
                    : ListView.separated(
                        itemCount: institutes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final institute = institutes[index];

                          return InstituteCard(
                            institute: institute,
                            onTap: _isSelectingInstitute
                                ? () {}
                                : () => _selectInstitute(institute),
                          );
                        },
                      ),
              ),

              if (_isSelectingInstitute) ...[
                const LinearProgressIndicator(color: AppColors.primary),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
