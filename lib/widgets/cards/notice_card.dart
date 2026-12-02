import 'package:flutter/material.dart';

import '../../models/notice_model.dart';

class NoticeCard extends StatelessWidget {
  final NoticeModel notice;
  final VoidCallback onTap;

  const NoticeCard({super.key, required this.notice, required this.onTap});

  Color get alertColor {
    switch (notice.tone.toLowerCase()) {
      case 'good':
        return Colors.green;
      case 'warn':
        return const Color(0xFFF5A623);
      case 'bad':
        return Colors.red;
      default:
        return const Color(0xFF526184);
    }
  }

  IconData get alertIcon {
    switch (notice.tone.toLowerCase()) {
      case 'good':
        return Icons.check_circle_outline;
      case 'warn':
        return Icons.warning_amber_rounded;
      case 'bad':
        return Icons.error_outline;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFEAE4E4),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(alertIcon, color: alertColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  notice.text,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF44547F),
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: Color(0xFF3D5AFE),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
