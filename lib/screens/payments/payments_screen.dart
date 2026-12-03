import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/student_search_field.dart';
import 'student_payment_details_screen.dart';
import '../../providers/payment_provider.dart';
import 'receipts_tab.dart';
import 'outstanding_tab.dart';
import 'refunds_tab.dart';
import '../../core/services/payment_service.dart';
import '../../models/payment_model.dart';

class PaymentsScreen extends StatefulWidget {
  final int instituteId;

  const PaymentsScreen({super.key, required this.instituteId});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _receiptsRefreshKey = 0;
  int _outstandingRefreshKey = 0;

  final PaymentService _paymentService = PaymentService();

  // PaymentStudent? _apiStudent;
  List<PaymentStudent> _apiStudents = [];
  bool _searching = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);

    // Refresh receipts when the Receipts tab is selected.
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;

      if (_tabController.index == 1) {
        setState(() {
          _receiptsRefreshKey++;
        });
      }

      if (_tabController.index == 2) {
        setState(() {
          _outstandingRefreshKey++;
        });
      }
    });

    // _loadStudents();
  }

  Future<void> _searchApiStudent(String query) async {
    if (!context.read<SelectedInstituteProvider>().canCreateModule(
      'Payments',
    )) {
      return;
    }
    final searchQuery = query.trim();

    if (searchQuery.isEmpty || searchQuery.length < 2) {
      setState(() {
        _apiStudents = [];
        _searchError = null;
        _searching = false;
      });
      return;
    }

    setState(() {
      _searching = true;
      _apiStudents = [];
      _searchError = null;
    });

    debugPrint('[Payments Screen] Searching for: $searchQuery');

    try {
      final students = await _paymentService.findStudent(searchQuery);

      if (!mounted) return;

      setState(() {
        _apiStudents = students;
        _searching = false;

        if (students.isEmpty) {
          _searchError = 'No students found.';
        }
      });

      debugPrint(
        '[Payments Screen] Search completed. '
        '${students.length} student(s) displayed.',
      );
    } catch (error, stackTrace) {
      if (!mounted) return;

      debugPrint('[Payments Screen] Search error: $error');
      debugPrint('[Payments Screen] Stack trace: $stackTrace');

      setState(() {
        _searching = false;
        _apiStudents = [];
        _searchError = error.toString();
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _collectTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: StudentSearchField(
            students: const [],
            onResultsChanged: (_) {},
            onApiSearch: _searchApiStudent,
          ),
        ),

        Expanded(
          child: _searching
              ? const Center(child: CircularProgressIndicator())
              : _searchError != null
              ? Center(child: Text(_searchError!, textAlign: TextAlign.center))
              : _apiStudents.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.point_of_sale,
                        size: 60,
                        color: AppColors.primary,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Find the student',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.authHeading,
                        ),
                      ),
                      SizedBox(height: 8),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          'Search using the student name, '
                          'number, code, or QR code.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.authIcon,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _apiStudents.length,
                  itemBuilder: (context, index) {
                    final student = _apiStudents[index];

                    return ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(student.fullName),
                      subtitle: Text(
                        '${student.studentNo} · '
                        '${student.gradeName ?? student.studentCode}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        final selectedInstituteProvider = context
                            .read<SelectedInstituteProvider>();

                        if (!selectedInstituteProvider.canCreateModule(
                          'Payments',
                        )) {
                          return;
                        }

                        final paymentProvider = context.read<PaymentProvider>();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MultiProvider(
                              providers: [
                                ChangeNotifierProvider<
                                  SelectedInstituteProvider
                                >.value(value: selectedInstituteProvider),
                                ChangeNotifierProvider<PaymentProvider>.value(
                                  value: paymentProvider,
                                ),
                              ],
                              child: StudentPaymentDetailsScreen(
                                instituteId: widget.instituteId,
                                apiStudent: student,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<SelectedInstituteProvider>();
    final canViewPayments = permissions.canViewModule('Payments');
    final canCreatePayments = permissions.canCreateModule('Payments');
    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        elevation: 0,
        title: const Text(
          'Payments',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.authIcon,
          indicatorColor: AppColors.primary,
          labelStyle: const TextStyle(fontSize: 11),
          tabs: const [
            Tab(text: 'Collect'),
            Tab(text: 'Receipts'),
            Tab(text: 'Outstanding'),
            Tab(text: 'Refunds'),
          ],
        ),
      ),
      body: !canViewPayments && !canCreatePayments
          ? const Center(
              child: Text('You do not have permission to access payments.'),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                canCreatePayments
                    ? _collectTab()
                    : const Center(
                        child: Text(
                          'You do not have permission to collect payments.',
                        ),
                      ),
                canViewPayments
                    ? ReceiptsTab(
                        key: ValueKey(
                          '${widget.instituteId}-$_receiptsRefreshKey',
                        ),
                        instituteId: widget.instituteId,
                      )
                    : const Center(
                        child: Text(
                          'You do not have permission to view receipts.',
                        ),
                      ),
                canViewPayments
                    ? OutstandingTab(
                        key: ValueKey(
                          '${widget.instituteId}-$_outstandingRefreshKey',
                        ),
                        instituteId: widget.instituteId,
                      )
                    : const Center(
                        child: Text(
                          'You do not have permission to view outstanding payments.',
                        ),
                      ),
                canViewPayments
                    ? RefundsTab(instituteId: widget.instituteId)
                    : const Center(
                        child: Text(
                          'You do not have permission to view refunds.',
                        ),
                      ),
              ],
            ),
    );
  }
}
