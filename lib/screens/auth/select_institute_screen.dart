import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/dashboard_provider.dart';
import '../dashboard/institute_dashboard_screen.dart';
import '../../providers/notification_provider.dart';
import '../../providers/selected_institute_provider.dart';

import '../../models/institute_model.dart';
import '../../widgets/cards/institute_card.dart';
import '../../providers/profile_provider.dart';
import '../../core/services/select_institute_service.dart';
import '../../core/theme/app_colors.dart';

class SelectInstituteScreen extends StatefulWidget {
  final String userName;

  const SelectInstituteScreen({super.key, required this.userName});

  @override
  State<SelectInstituteScreen> createState() => _SelectInstituteScreenState();
}

class _SelectInstituteScreenState extends State<SelectInstituteScreen> {
  final SelectInstituteService _service = SelectInstituteService();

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

  // Temporary data until the backend is ready
  // static const List<InstituteModel> institutes = [
  //   InstituteModel(
  //     id: 1,
  //     name: 'Sipsala Institute - Gampaha',
  //     role: 'Institute Admin',
  //     company: 'Sipsala Education (Pvt) Ltd',
  //   ),
  //   InstituteModel(
  //     id: 2,
  //     name: 'Sipsala Institute - Kandy',
  //     role: 'Institute Admin',
  //     company: 'Sipsala Education (Pvt) Ltd',
  //   ),
  // ];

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
              Navigator.of(context).popUntil((route) => route.isFirst);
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
                            onTap: () {
                              // NEXT STEP:
                              // Call POST Auth/SelectInstitute here.
                              //
                              // Do not navigate to the dashboard yet.
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Selected ${institute.name}'),
                                ),
                              );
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
  }
}
