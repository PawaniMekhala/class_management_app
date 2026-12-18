import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class SignInHeader extends StatelessWidget {
  final String logoPath;
  final double logoWidth;
  final double logoHeight;
  final String? title;
  final String? subtitle;

  const SignInHeader({
    super.key,
    this.logoPath = 'assets/images/class_logo.png',
    this.logoWidth = 200,
    this.logoHeight = 200,
    this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Image.asset(
          logoPath,
          width: logoWidth,
          height: logoHeight,
          fit: BoxFit.contain,
        ),

        if (title != null) ...[
          const SizedBox(height: 12),
          Text(
            title!,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: AppColors.authHeading,
            ),
          ),
        ],

        if (subtitle != null) ...[
          const SizedBox(height: 5),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
