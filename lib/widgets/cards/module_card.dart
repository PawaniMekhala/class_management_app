// import 'package:flutter/material.dart';

// import '../../core/theme/app_colors.dart';

// class ModuleCard extends StatelessWidget {
//   final String title;
//   final String description;
//   final IconData icon;
//   final VoidCallback onTap;

//   const ModuleCard({
//     super.key,
//     required this.title,
//     required this.description,
//     required this.icon,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
//           child: Row(
//             children: [
//               Container(
//                 width: 32,
//                 height: 36,
//                 decoration: const BoxDecoration(
//                   color: AppColors.moduleIconBackground,
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(icon, color: AppColors.authHeading, size: 19),
//               ),

//               const SizedBox(width: 12),

//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: const TextStyle(
//                         color: AppColors.authHeading,
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 3),
//                     Text(
//                       description,
//                       style: const TextStyle(
//                         color: AppColors.authIcon,
//                         fontSize: 11,
//                         height: 1.3,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               const Icon(
//                 Icons.chevron_right,
//                 color: AppColors.primary,
//                 size: 20,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class ModuleCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;

  const ModuleCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final disabledColor = Colors.grey.shade400;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 36,
                decoration: BoxDecoration(
                  color: enabled
                      ? AppColors.moduleIconBackground
                      : Colors.grey.shade200,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: enabled ? AppColors.authHeading : disabledColor,
                  size: 19,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: enabled ? AppColors.authHeading : disabledColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: TextStyle(
                        color: enabled ? AppColors.authIcon : disabledColor,
                        fontSize: 11,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                enabled ? Icons.chevron_right : Icons.lock_outline,
                color: enabled ? AppColors.primary : disabledColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
