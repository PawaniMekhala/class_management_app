import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class DashboardStatModel {
  final String title;
  final String value;
  final String? subtitle;
  final Color valueColor;

  // Additional API fields.
  final String? key;
  final String? module;
  final String? group;

  const DashboardStatModel({
    required this.title,
    required this.value,
    this.subtitle,
    this.valueColor = AppColors.authHeading,
    this.key,
    this.module,
    this.group,
  });

  factory DashboardStatModel.fromJson(Map<String, dynamic> json) {
    final tone = json['tone']?.toString() ?? 'normal';

    Color color;

    switch (tone) {
      case 'good':
        color = AppColors.success;
        break;

      case 'warn':
        color = AppColors.warning;
        break;

      case 'bad':
        color = AppColors.error;
        break;

      default:
        color = AppColors.authHeading;
    }

    return DashboardStatModel(
      title: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      subtitle: json['hint']?.toString(),
      valueColor: color,
      key: json['key']?.toString(),
      module: json['module']?.toString(),
      group: json['group']?.toString(),
    );
  }
}
