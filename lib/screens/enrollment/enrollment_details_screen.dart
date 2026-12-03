import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/selected_institute_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/enrollment_provider.dart';
import '../../widgets/dialogs/app_message_dialog.dart';

class EnrollmentDetailsScreen extends StatefulWidget {
  final String enrollmentId;

  const EnrollmentDetailsScreen({super.key, required this.enrollmentId});

  @override
  State<EnrollmentDetailsScreen> createState() =>
      _EnrollmentDetailsScreenState();
}

class _EnrollmentDetailsScreenState extends State<EnrollmentDetailsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final canView = context.read<SelectedInstituteProvider>().canViewModule(
        'Enrollment',
      );

      if (!canView) return;

      context.read<EnrollmentProvider>().loadEnrollmentDetails(
        widget.enrollmentId,
      );
    });
  }

  Future<void> _changeStatus(BuildContext context, String status) async {
    if (!context.read<SelectedInstituteProvider>().canEditModule(
      'Enrollment',
    )) {
      return;
    }

    final provider = context.read<EnrollmentProvider>();
    final record = provider.selectedEnrollment;

    if (record == null) return;

    try {
      await provider.changeStatus(record, status);

      if (!context.mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Success',
        message: 'Enrollment status updated successfully.',
        type: AppMessageType.success,
      );
    } catch (e) {
      if (!context.mounted) return;

      await AppMessageDialog.show(
        context,
        title: 'Error',
        message: 'Unable to update enrollment: $e',
        type: AppMessageType.error,
      );
    }
  }

  String _formatTime(String? value) {
    if (value == null || value.isEmpty) return '—';

    final parts = value.split(':');

    if (parts.length < 2) return value;

    final hour = int.tryParse(parts[0]);

    if (hour == null) return value;

    final minute = parts[1];

    return '${hour % 12 == 0 ? 12 : hour % 12}:$minute '
        '${hour >= 12 ? 'PM' : 'AM'}';
  }

  Widget _amount(String title, double value, {bool red = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              'Rs. ${value.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: red ? Colors.redAccent : AppColors.authHeading,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.authHeading,
      ),
    );
  }

  Widget _scheduleTile(Map<String, dynamic> schedule) {
    final day = schedule['dayOfWeek']?.toString() ?? 'Unknown day';
    final startTime = schedule['startTime']?.toString();
    final endTime = schedule['endTime']?.toString();
    final hallName = schedule['hallName']?.toString() ?? 'No hall assigned';
    final effectiveFrom = schedule['effectiveFrom']?.toString() ?? '';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.moduleIconBackground,
        child: Text(
          day.length >= 3 ? day.substring(0, 3) : day,
          style: const TextStyle(fontSize: 11),
        ),
      ),
      title: Text(
        '${_formatTime(startTime)} – ${_formatTime(endTime)}',
        style: const TextStyle(fontSize: 12),
      ),
      subtitle: Text(
        '$hallName${effectiveFrom.isNotEmpty ? ' · From $effectiveFrom' : ''}',
        style: const TextStyle(fontSize: 11),
      ),
    );
  }

  Widget _feeCard(Map<String, dynamic> fee) {
    final description = fee['description']?.toString() ?? 'Fee';
    final feeType = fee['feeType']?.toString() ?? '';
    final status = fee['status']?.toString() ?? '';
    final amount = (fee['amount'] as num?)?.toDouble() ?? 0.0;
    final discountAmount = (fee['discountAmount'] as num?)?.toDouble() ?? 0.0;
    final netAmount = (fee['netAmount'] as num?)?.toDouble() ?? 0.0;
    final paidAmount = (fee['paidAmount'] as num?)?.toDouble() ?? 0.0;
    final dueDate = fee['dueDate']?.toString() ?? '—';
    final periodStart = fee['periodStart']?.toString() ?? '';
    final periodEnd = fee['periodEnd']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.authHeading,
                  ),
                ),
              ),
              if (status.isNotEmpty)
                Chip(
                  label: Text(status, style: const TextStyle(fontSize: 10)),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (feeType.isNotEmpty)
            Text(
              feeType,
              style: const TextStyle(fontSize: 10, color: AppColors.authIcon),
            ),
          const Divider(height: 20),
          _feeRow('Amount', amount),
          _feeRow('Discount', discountAmount),
          _feeRow('Net amount', netAmount),
          _feeRow('Paid amount', paidAmount),
          const SizedBox(height: 6),
          Text(
            'Due date: $dueDate',
            style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
          ),
          if (periodStart.isNotEmpty || periodEnd.isNotEmpty)
            Text(
              'Period: $periodStart – $periodEnd',
              style: const TextStyle(fontSize: 11, color: AppColors.authIcon),
            ),
        ],
      ),
    );
  }

  Widget _feeRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11)),
          Text(
            'Rs. ${amount.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canViewEnrollment = context
        .watch<SelectedInstituteProvider>()
        .canViewModule('Enrollment');

    final canEditEnrollment = context
        .watch<SelectedInstituteProvider>()
        .canEditModule('Enrollment');

    final provider = context.watch<EnrollmentProvider>();

    if (provider.isDetailsLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (provider.detailsError != null) {
      return Scaffold(body: Center(child: Text(provider.detailsError!)));
    }

    final record = provider.selectedEnrollment;

    if (record == null) {
      return const Scaffold(
        body: Center(child: Text('No enrollment details found')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.profileBackground,
      appBar: AppBar(
        title: Text(record.studentName, style: const TextStyle(fontSize: 16)),
        backgroundColor: AppColors.profileBackground,
        foregroundColor: AppColors.authHeading,
        actions: [
          if (canEditEnrollment)
            PopupMenuButton<String>(
              tooltip: 'Manage enrollment',
              onSelected: (status) => _changeStatus(context, status),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'Enrolled', child: Text('Set enrolled')),
                PopupMenuItem(value: 'Suspended', child: Text('Suspend')),
                PopupMenuItem(value: 'Dropped', child: Text('Drop')),
                PopupMenuItem(value: 'Completed', child: Text('Complete')),
              ],
            ),
        ],
      ),
      body: !canViewEnrollment
          ? const Center(
              child: Text('You do not have permission to view enrollments.'),
            )
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              record.className,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w500,
                                color: AppColors.authHeading,
                              ),
                            ),
                          ),
                          Chip(label: Text(record.status)),
                        ],
                      ),
                      Text(
                        '${record.classCode} · ${record.subjectName} · '
                        '${record.teacherName}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.authIcon,
                        ),
                      ),
                      const Divider(height: 24),
                      Text(
                        '${record.studentName} · ${record.studentCode}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Student No: ${record.studentNo}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      Text(
                        'Mobile: ${record.studentMobile ?? '—'}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      Text(
                        'Enrolled: ${record.enrolledDate}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      Text(
                        'Plan: ${record.paymentPlanName}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      if (record.discountName != null &&
                          record.discountName!.isNotEmpty)
                        Text(
                          'Discount: ${record.discountName}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      Text(
                        'Origin: ${record.origin}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _amount('Charged', record.totalCharged),
                    const SizedBox(width: 3),
                    _amount('Paid', record.totalPaid),
                    const SizedBox(width: 3),
                    _amount('Balance', record.balance, red: true),
                  ],
                ),
                const SizedBox(height: 22),
                _sectionTitle('Weekly schedule'),
                const SizedBox(height: 8),
                if (record.schedules.isEmpty)
                  const Text(
                    'No schedule available',
                    style: TextStyle(color: AppColors.authIcon),
                  ),
                for (final schedule in record.schedules)
                  _scheduleTile(schedule),
                const SizedBox(height: 20),
                _sectionTitle('Charges'),
                const SizedBox(height: 10),
                if (record.fees.isEmpty)
                  const Text(
                    'No fee records available',
                    style: TextStyle(fontSize: 11, color: AppColors.authIcon),
                  ),
                for (final fee in record.fees) _feeCard(fee),
              ],
            ),
    );
  }
}
