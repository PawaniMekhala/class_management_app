import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../models/institute_model.dart';

class InstituteCard extends StatelessWidget {
  final InstituteModel institute;
  final VoidCallback? onTap;

  // Optional properties for reuse
  final bool isBranch;
  final bool isCurrent;
  final String? subtitle;

  const InstituteCard({
    super.key,
    required this.institute,
    this.onTap,
    this.isBranch = false,
    this.isCurrent = false,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isBranch ? AppColors.profileBackground : AppColors.surface,
      borderRadius: BorderRadius.circular(isBranch ? 0 : 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(isBranch ? 0 : 16),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isBranch ? 18 : 12,
            vertical: isBranch ? 10 : 14,
          ),
          child: Row(
            children: [
              // Institute icon
              Container(
                width: isBranch ? 34 : 40,
                height: isBranch ? 34 : 40,
                decoration: const BoxDecoration(
                  color: AppColors.moduleIconBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.account_balance,
                  color: AppColors.primary,
                  size: isBranch ? 18 : 22,
                ),
              ),

              const SizedBox(width: 10),

              // Institute information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      institute.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.authHeading,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      isBranch
                          ? (subtitle ?? '')
                          : '${institute.role} · ${institute.company}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.authIcon,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              if (isBranch) ...[
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.profileDivider),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Current',
                      style: TextStyle(fontSize: 10, color: AppColors.authIcon),
                    ),
                  ),
              ] else
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.primary,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
