import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/staff_model.dart';

class StaffCard extends StatelessWidget {
  final StaffModel staff;
  final VoidCallback? onTap;

  const StaffCard({super.key, required this.staff, this.onTap});

  @override
  Widget build(BuildContext context) {
    final initial = staff.name.isNotEmpty ? staff.name[0].toUpperCase() : '?';

    final statusColor = staff.isActive ? Colors.green : Colors.red;
    final statusText = staff.isActive ? 'Active' : 'Disabled';

    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.primary.withValues(alpha: 0.10),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.authHeading,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${staff.role} · ${staff.staffCode}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.authIcon,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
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
