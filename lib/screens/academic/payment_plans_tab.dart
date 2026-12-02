import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/payment_plan_provider.dart';
import 'payment_plan_details_screen.dart';

class PaymentPlansTab extends StatefulWidget {
  final int instituteId;

  const PaymentPlansTab({super.key, required this.instituteId});

  @override
  State<PaymentPlansTab> createState() => _PaymentPlansTabState();
}

class _PaymentPlansTabState extends State<PaymentPlansTab> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PaymentPlansTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.instituteId != widget.instituteId) {
      _searchController.clear();
      _load();
    }
  }

  void _load() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final permissions = context.read<SelectedInstituteProvider>();

      if (!permissions.canViewModule('Academic')) return;

      context.read<PaymentPlanProvider>().loadPlans(widget.instituteId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _money(double value) {
    return value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2);
  }

  String _subtitle(dynamic plan) {
    final amount = 'Rs. ${_money(plan.fee)}';

    switch (plan.planType) {
      case 'OneTime':
        return 'One-time · $amount once';

      case 'TimeBased':
        return 'Time based · $amount / '
            '${(plan.period ?? 'period').toString().toLowerCase()}';

      case 'AttendanceBased':
        return 'Attendance based · $amount '
            'for ${plan.numberOfSessions ?? 0} sessions';

      case 'Installment':
        return 'Installments · $amount '
            'in ${plan.numberOfInstallments ?? 0} installments';

      case 'FreeCard':
        final eligibility = plan.freeCardEligibility;
        return 'Free card · Free'
            '${eligibility == null || eligibility.isEmpty ? '' : ' · $eligibility'}';

      default:
        return 'Payment plan · $amount';
    }
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'OneTime':
        return Icons.receipt_long_outlined;
      case 'TimeBased':
        return Icons.calendar_month_outlined;
      case 'AttendanceBased':
        return Icons.confirmation_number_outlined;
      case 'Installment':
        return Icons.view_column_outlined;
      case 'FreeCard':
        return Icons.card_giftcard_outlined;
      default:
        return Icons.payments_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final canViewAcademic = context
        .watch<SelectedInstituteProvider>()
        .canViewModule('Academic');

    if (!canViewAcademic) {
      return const Center(
        child: Text('You do not have permission to view payment plans.'),
      );
    }
    return Consumer<PaymentPlanProvider>(
      builder: (context, provider, _) {
        final plans = provider.plans;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: provider.searchPlans,
                cursorColor: AppColors.primary,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.authHeading,
                ),
                decoration: InputDecoration(
                  hintText: 'Search payment plans',
                  hintStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.authIcon,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.authIcon,
                    size: 19,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.profileDivider,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.errorMessage != null
                  ? Center(child: Text(provider.errorMessage!))
                  : plans.isEmpty
                  ? const Center(child: Text('No payment plans found'))
                  : RefreshIndicator(
                      onRefresh: () => provider.loadPlans(widget.instituteId),
                      child: ListView.separated(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: plans.length,
                        separatorBuilder: (_, _) => const Divider(
                          height: 1,
                          color: AppColors.profileDivider,
                        ),
                        itemBuilder: (context, index) {
                          final plan = plans[index];

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.moduleIconBackground,
                              child: Icon(
                                _iconFor(plan.planType),
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              plan.name,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.authHeading,
                              ),
                            ),
                            subtitle: Text(
                              _subtitle(plan),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.authIcon,
                              ),
                            ),
                            trailing: plan.classCount > 0
                                ? Text(
                                    '${plan.classCount} classes',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: AppColors.authIcon,
                                    ),
                                  )
                                : null,
                            onTap: () {
                              if (!context
                                  .read<SelectedInstituteProvider>()
                                  .canViewModule('Academic')) {
                                return;
                              }

                              final paymentProvider = context
                                  .read<PaymentPlanProvider>();
                              final selectedProvider = context
                                  .read<SelectedInstituteProvider>();

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MultiProvider(
                                    providers: [
                                      ChangeNotifierProvider<
                                        SelectedInstituteProvider
                                      >.value(value: selectedProvider),
                                      ChangeNotifierProvider<
                                        PaymentPlanProvider
                                      >.value(value: paymentProvider),
                                    ],
                                    child: PaymentPlanDetailsScreen(
                                      instituteId: widget.instituteId,
                                      planId: plan.id,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
