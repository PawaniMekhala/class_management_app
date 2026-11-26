import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/outstanding_model.dart';
import '../../models/payment_model.dart';

class OutstandingCard extends StatelessWidget {
  final OutstandingModel? outstanding;
  final PaymentOutstandingItem? apiOutstanding;
  final VoidCallback? onTap;

  const OutstandingCard({
    super.key,
    this.outstanding,
    this.apiOutstanding,
    this.onTap,
  }) : assert(
         outstanding != null || apiOutstanding != null,
         'An outstanding record must be provided.',
       );

  String _money(double amount) {
    return amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2);
  }

  @override
  Widget build(BuildContext context) {
    // Values for the existing demo model
    final demo = outstanding;

    // Values for the backend API model
    final api = apiOutstanding;

    final studentName = api != null ? api.studentName : demo!.student.name;

    final className = api != null
        ? (api.className ?? 'Class not specified')
        : demo!.charge.className;

    final description = api != null
        ? api.description
        : demo!.charge.description;

    final isOverdue = api != null ? api.isOverdue : demo!.isOverdue;

    final daysOverdue = api != null ? api.daysOverdue : demo!.daysOverdue;

    final mobile = api != null ? api.mobile : demo!.student.mobile;

    final balance = api != null ? api.balance : demo!.balance;

    return Material(
      color: AppColors.profileBackground,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      studentName,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.authHeading,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '$className — '
                      '$description · '
                      '${isOverdue ? '$daysOverdue days overdue' : 'Not overdue'}'
                      '${mobile == null || mobile.isEmpty ? '' : ' · $mobile'}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.authIcon,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Text(
                  'Rs. ${_money(balance)}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
